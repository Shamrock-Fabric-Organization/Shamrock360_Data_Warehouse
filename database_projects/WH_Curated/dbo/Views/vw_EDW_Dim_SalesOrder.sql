CREATE OR ALTER VIEW [dbo].[vw_EDW_Dim_SalesOrder]
AS
/*
    Sales order dimension: the D365 sales orders plus one row per legacy company and order number.
    Part 1: tbl_DIM_SalesOrder unchanged (includes the -1 Unknown row).
    Part 2: legacy orders from the six active legacy branches of vw_EDW_Fact_Sales.
      - Lines with a NULL or blank order number are left out.
      - A legacy order whose company and number are already in tbl_DIM_SalesOrder is left out.
      - SalesOrderKey is a repeatable hash of company and order number.
      - Order date = earliest. Ship date = latest. Open if any line is open.
      - Text that differs between lines: the lowest non-blank value.
*/
WITH legacy_lines AS (
    SELECT
         '1 Legacy fact' AS branch
        ,CASE WHEN s.Cmpny in ('001','002') then '101' WHEN s.Cmpny = '101' THEN '301' WHEN s.Cmpny = '201' THEN '501' WHEN s.CMPNY = '999' THEN '301' else s.Cmpny end AS company
        ,UPPER(LTRIM(RTRIM(s.[Order No]))) AS order_id
        ,s.[OrderDate] AS order_date
        ,s.[ShipDate] AS ship_date
        ,s.[RecordType] AS record_type
        ,'USD' AS currency
        ,s.[Warehouse] AS warehouse
        ,s.[Customer PO] AS customer_po
        ,s.[IncoTerms] AS delivery_term
        ,CAST(NULL AS varchar(50)) AS salesperson
        ,CAST(NULL AS varchar(50)) AS ship_to_name
    FROM [dbo].[legacy_tbl_Fact_Sales] s
    -- Filter copied from the same branch of vw_EDW_Fact_Sales.
    WHERE ( s.Source NOT IN ('BRILJANT', 'TEDA', 'Imputed Data') --Exclude these sources entirely   --  'tbl_Archive_Fact_Sales'   Corby 1/23
    AND NOT (s.RecordType = 'Open Order' AND s.Source = 'US (Core) RESULTS') --Exclude Open Orders from US Core
	AND NOT (s.RecordType IN ('Budget 2024','Budget 2025') )
--AND Cast([InvoiceDate] AS DATE) between '2023-01-01' and '2023-12-31'
    )
      AND LTRIM(RTRIM(ISNULL(s.[Order No], ''))) <> ''

    UNION ALL

    SELECT
         '2 BVBA current' AS branch
        ,CASE WHEN f.Cmpny in ('001','002') then '101' WHEN f.Cmpny = '101' THEN '301' WHEN f.Cmpny = '201' THEN '501' WHEN f.CMPNY = '999' THEN '301' else f.Cmpny end AS company
        ,UPPER(LTRIM(RTRIM(f.[Order No]))) AS order_id
        ,f.[Ord Date] AS order_date
        ,TRY_CONVERT(datetime2(6), f.[Ship Date]) AS ship_date
        ,'Closed Order' AS record_type
        ,'EUR' AS currency
        ,f.[Warehouse] AS warehouse
        ,f.[Customer PO] AS customer_po
        ,f.[FOB Terms] AS delivery_term
        ,f.[Salesman Name] AS salesperson
        ,f.[Ship To Name] AS ship_to_name
    FROM [dbo].[tbl_RESULTSSLSBYYR_BVBA] f
    -- Filter as in the same branch of vw_EDW_Fact_Sales; TRY_CAST so one bad date cannot stop the dimension load.
    WHERE ( [Customer No] NOT LIKE 'SHAM%'
	AND TRY_CAST([Invoice Date] AS DATE) >= '2026-01-01'
    )
      AND LTRIM(RTRIM(ISNULL(f.[Order No], ''))) <> ''

    UNION ALL

    SELECT
         '3 TEDA closed' AS branch
        ,'501' AS company
        ,UPPER(LTRIM(RTRIM(f.[Order No]))) AS order_id
        ,f.[Order Date] AS order_date
        ,f.[Invoice Date] AS ship_date
        ,'Closed Order' AS record_type
        ,'USD' AS currency
        ,'201' AS warehouse
        ,CAST(NULL AS varchar(50)) AS customer_po
        ,CAST(NULL AS varchar(50)) AS delivery_term
        ,f.[Salesman Name] AS salesperson
        ,CAST(NULL AS varchar(50)) AS ship_to_name
    FROM [dbo].[tbl_RESULTSSLSBYYR_TEDA] f
    -- Filter copied from the same branch of vw_EDW_Fact_Sales.
    WHERE (
[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
and [Customer Name] not like '%SHAM%'
and isNull([Invoice No],'0')<>'0'
and CAST([Invoice Date] as date)>= '2026-01-01'
    )
      AND LTRIM(RTRIM(ISNULL(f.[Order No], ''))) <> ''

    UNION ALL

    SELECT
         '4 TEDA open' AS branch
        ,'501' AS company
        ,UPPER(LTRIM(RTRIM(f.[Order No]))) AS order_id
        ,f.[Order Date] AS order_date
        ,f.[Expected Ship Date] AS ship_date
        ,'Open Order' AS record_type
        ,'USD' AS currency
        ,'201' AS warehouse
        ,CAST(NULL AS varchar(50)) AS customer_po
        ,CAST(NULL AS varchar(50)) AS delivery_term
        ,f.[Salesman Name] AS salesperson
        ,CAST(NULL AS varchar(50)) AS ship_to_name
    FROM [dbo].[tbl_RESULTSSLSBYYR_TEDA] f
    -- Filter copied from the same branch of vw_EDW_Fact_Sales.
    WHERE (
[Customer No] not in ('C1E101','C1E201')
and [Customer Name] not like '%SHAM%'
and isNull([Invoice No],'Open Order')='Open Order'
    )
      AND LTRIM(RTRIM(ISNULL(f.[Order No], ''))) <> ''

    UNION ALL

    SELECT
         '5 BVBA thru 2025' AS branch
        ,CASE WHEN f.Cmpny in ('001','002') then '101' WHEN f.Cmpny = '101' THEN '301' WHEN f.Cmpny = '201' THEN '501' WHEN f.CMPNY = '999' THEN '301' else f.Cmpny end AS company
        ,UPPER(LTRIM(RTRIM(f.[Order No]))) AS order_id
        ,f.[Ord Date] AS order_date
        ,TRY_CONVERT(datetime2(6), f.[Ship Date]) AS ship_date
        ,'Closed Order' AS record_type
        ,'EUR' AS currency
        ,f.[Warehouse] AS warehouse
        ,f.[Customer PO] AS customer_po
        ,f.[FOB Terms] AS delivery_term
        ,f.[Salesman Name] AS salesperson
        ,f.[Ship To Name] AS ship_to_name
    FROM [dbo].[tbl_RESULTSSLSBYYR_BVBA_Thru2025] f
    -- Filter as in the same branch of vw_EDW_Fact_Sales; TRY_CAST so one bad date cannot stop the dimension load.
    WHERE ( [Customer No] NOT LIKE 'SHAM%'
AND TRY_CAST([Invoice Date] AS DATE) >= '2022-01-31'
    )
      AND LTRIM(RTRIM(ISNULL(f.[Order No], ''))) <> ''

    UNION ALL

    SELECT
         '6 TEDA thru 2025' AS branch
        ,'501' AS company
        ,UPPER(LTRIM(RTRIM(f.[Order No]))) AS order_id
        ,f.[Order Date] AS order_date
        ,f.[Invoice Date] AS ship_date
        ,'Closed Order' AS record_type
        ,'USD' AS currency
        ,'201' AS warehouse
        ,CAST(NULL AS varchar(50)) AS customer_po
        ,CAST(NULL AS varchar(50)) AS delivery_term
        ,f.[Salesman Name] AS salesperson
        ,CAST(NULL AS varchar(50)) AS ship_to_name
    FROM [dbo].[tbl_RESULTSSLSBYYR_TEDA_Thru2025] f
    -- Filter copied from the same branch of vw_EDW_Fact_Sales.
    WHERE (
[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
and isNull([Invoice No],'0')<>'0'
    )
      AND LTRIM(RTRIM(ISNULL(f.[Order No], ''))) <> ''
),
legacy_orders AS (
    SELECT
         company
        ,order_id
        ,MAX(CASE WHEN record_type = 'Open Order' THEN 1 ELSE 0 END) AS is_open
        ,MIN(CASE WHEN CAST(order_date AS date) > '1900-01-01' THEN CAST(order_date AS date) END) AS order_date
        ,MAX(CASE WHEN CAST(ship_date AS date) > '1900-01-01' THEN CAST(ship_date AS date) END) AS ship_date
        ,MIN(currency) AS currency
        ,MIN(CASE WHEN LTRIM(RTRIM(warehouse)) <> '' THEN warehouse END) AS warehouse
        ,MIN(CASE WHEN LTRIM(RTRIM(customer_po)) <> '' THEN customer_po END) AS customer_po
        ,MIN(CASE WHEN LTRIM(RTRIM(delivery_term)) <> '' THEN delivery_term END) AS delivery_term
        ,MIN(CASE WHEN LTRIM(RTRIM(salesperson)) <> '' THEN salesperson END) AS salesperson
        ,MIN(CASE WHEN LTRIM(RTRIM(ship_to_name)) <> '' THEN ship_to_name END) AS ship_to_name
    FROM legacy_lines
    GROUP BY company, order_id
)
SELECT
     d.[SalesOrderKey]
    ,d.[CMPNY]
    ,d.[SalesOrderId]
    ,d.[SalesType]
    ,d.[SalesTypeDesc]
    ,d.[SalesStatus]
    ,d.[SalesStatusDesc]
    ,d.[DocumentStatus]
    ,d.[DocumentStatusDesc]
    ,d.[SalesOriginId]
    ,d.[SalesPoolId]
    ,d.[DeliveryModeCode]
    ,d.[DeliveryModeDescription]
    ,d.[DeliveryTermCode]
    ,d.[DeliveryTermDescription]
    ,d.[DeliveryName]
    ,d.[DeliveryReason]
    ,d.[SiteId]
    ,d.[WarehouseId]
    ,d.[PaymentTermId]
    ,d.[PaymentTermDescription]
    ,d.[CurrencyCode]
    ,d.[SalesResponsiblePersonnelNo]
    ,d.[SalesResponsibleName]
    ,d.[SalesTakerPersonnelNo]
    ,d.[SalesTakerName]
    ,d.[CustomerPONumber]
    ,d.[QuotationId]
    ,d.[ProjectId]
    ,d.[ReturnItemNum]
    ,d.[OrderCreatedDate]
    ,d.[ShippingDateRequested]
    ,d.[ShippingDateConfirmed]
    ,d.[ReceiptDateRequested]
    ,d.[ReceiptDateConfirmed]
    ,d.[CreatedDateTime]
    ,d.[ModifiedDateTime]
    ,d.[Source]
    ,d.[RecordEffectiveStartDate]
    ,d.[RecordEffectiveEndDate]
    ,d.[RecordStatus]
FROM [dbo].[tbl_DIM_SalesOrder] d

UNION ALL

SELECT
     CAST(ABS(CAST(CAST(HASHBYTES('SHA2_256', CONCAT('LEGACY|', o.company, '|', o.order_id)) AS BINARY(8)) AS BIGINT)) AS bigint) AS [SalesOrderKey]
    ,CAST(o.company AS varchar(8000)) AS [CMPNY]
    ,CAST(o.order_id AS varchar(8000)) AS [SalesOrderId]
    ,CAST(NULL AS bigint) AS [SalesType]
    ,CAST(NULL AS varchar(13)) AS [SalesTypeDesc]
    ,CAST(CASE WHEN o.is_open = 1 THEN 1 ELSE 3 END AS bigint) AS [SalesStatus]
    ,CAST(CASE WHEN o.is_open = 1 THEN 'Open' ELSE 'Invoiced' END AS varchar(9)) AS [SalesStatusDesc]
    ,CAST(NULL AS bigint) AS [DocumentStatus]
    ,CAST(NULL AS varchar(28)) AS [DocumentStatusDesc]
    ,CAST(NULL AS varchar(8000)) AS [SalesOriginId]
    ,CAST(NULL AS varchar(8000)) AS [SalesPoolId]
    ,CAST(NULL AS varchar(8000)) AS [DeliveryModeCode]
    ,CAST(NULL AS varchar(8000)) AS [DeliveryModeDescription]
    ,CAST(o.delivery_term AS varchar(8000)) AS [DeliveryTermCode]
    ,CAST(NULL AS varchar(8000)) AS [DeliveryTermDescription]
    ,CAST(o.ship_to_name AS varchar(8000)) AS [DeliveryName]
    ,CAST(NULL AS varchar(8000)) AS [DeliveryReason]
    ,CAST(NULL AS varchar(8000)) AS [SiteId]
    ,CAST(o.warehouse AS varchar(8000)) AS [WarehouseId]
    ,CAST(NULL AS varchar(8000)) AS [PaymentTermId]
    ,CAST(NULL AS varchar(8000)) AS [PaymentTermDescription]
    ,CAST(o.currency AS varchar(8000)) AS [CurrencyCode]
    ,CAST(NULL AS varchar(8000)) AS [SalesResponsiblePersonnelNo]
    ,CAST(o.salesperson AS varchar(8000)) AS [SalesResponsibleName]
    ,CAST(NULL AS varchar(8000)) AS [SalesTakerPersonnelNo]
    ,CAST(NULL AS varchar(8000)) AS [SalesTakerName]
    ,CAST(o.customer_po AS varchar(8000)) AS [CustomerPONumber]
    ,CAST(NULL AS varchar(8000)) AS [QuotationId]
    ,CAST(NULL AS varchar(8000)) AS [ProjectId]
    ,CAST(NULL AS varchar(8000)) AS [ReturnItemNum]
    ,CAST(o.order_date AS date) AS [OrderCreatedDate]
    ,CAST(NULL AS date) AS [ShippingDateRequested]
    ,CAST(o.ship_date AS date) AS [ShippingDateConfirmed]
    ,CAST(NULL AS date) AS [ReceiptDateRequested]
    ,CAST(NULL AS date) AS [ReceiptDateConfirmed]
    ,CAST(NULL AS datetime2(6)) AS [CreatedDateTime]
    ,CAST(NULL AS datetime2(6)) AS [ModifiedDateTime]
    ,CAST('Legacy' AS varchar(6)) AS [Source]
    ,CAST('1900-01-01' AS datetime2(3)) AS [RecordEffectiveStartDate]
    ,CAST('2099-12-31' AS datetime2(3)) AS [RecordEffectiveEndDate]
    ,CAST(1 AS int) AS [RecordStatus]
FROM legacy_orders o
LEFT JOIN (
    SELECT DISTINCT CMPNY, UPPER(LTRIM(RTRIM(SalesOrderId))) AS SalesOrderId
    FROM [dbo].[tbl_DIM_SalesOrder]
) x
    ON x.CMPNY = o.company
        AND x.SalesOrderId = o.order_id
WHERE x.SalesOrderId IS NULL
GO
