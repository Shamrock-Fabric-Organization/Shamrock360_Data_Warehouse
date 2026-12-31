

CREATE OR ALTER  view [dbo].[tbl_Fact_SalesBudget] as  

-- 2026-12-08: lookups for CustAcct_EmployeeKey. Each lookup returns one row per key and a value only for a key that has exactly one source row (HAVING COUNT(*) = 1).
-- A key with more than one row gives no owner (-1, no tie-break), so no join to these lookups can multiply rows.
WITH own_emp_cur AS (
	SELECT e.Personnel_Number, MIN(e.EmployeeKey) AS EmployeeKey
	FROM WH_Curated.dbo.mtbl_EDW_DIM_Employee e
	WHERE e.RecordStatus = 1
	GROUP BY e.Personnel_Number
	HAVING COUNT(*) = 1
),
own_lda AS (
	-- legacy account (company converted to the D365 company, as the budget view converts it) with the owner personnel number from vw_Legacy_Salesman_Resolution
	SELECT l.CustomerID, CASE WHEN l.CMPNY IN ('001', '002') THEN '101' WHEN l.CMPNY = '101' THEN '301' WHEN l.CMPNY = '201' THEN '501' WHEN l.CMPNY = '999' THEN '301' ELSE l.CMPNY END AS Map_Company, MIN(r.Owner_Personnel_Number) AS Owner_Personnel_Number
	FROM WH_Curated.dbo.tbl_DIM_Accounts l
	LEFT JOIN WH_Curated.dbo.vw_Legacy_Salesman_Resolution r
		ON r.Legacy_Company = l.CMPNY
		AND r.Salesman = l.Salesman
	WHERE l.RecordStatus = 1
	GROUP BY l.CustomerID, CASE WHEN l.CMPNY IN ('001', '002') THEN '101' WHEN l.CMPNY = '101' THEN '301' WHEN l.CMPNY = '201' THEN '501' WHEN l.CMPNY = '999' THEN '301' ELSE l.CMPNY END
	HAVING COUNT(*) = 1
),
own_ct AS (
	SELECT c.accountnum, c.dataareaid, MIN(c.maincontactworker) AS maincontactworker
	FROM WH_Raw.dbo.CustTable c
	GROUP BY c.accountnum, c.dataareaid
	HAVING COUNT(*) = 1
),
own_hcm AS (
	SELECT h.recid, MIN(h.personnelnumber) AS personnelnumber
	FROM WH_Raw.dbo.hcmworker h
	GROUP BY h.recid
	HAVING COUNT(*) = 1
),
own_emp_tr AS (
	SELECT e.Personnel_Number, MIN(e.EmployeeKey) AS EmployeeKey
	FROM dbo.tbl_DIM_Employee e
	WHERE e.RecordStatus = 1
	GROUP BY e.Personnel_Number
	HAVING COUNT(*) = 1
),
-- 2026-12-30: one employee row per personnel number for the budget EmployeeKey (branches 2 and 3). A person with a closed and a current record repeated every budget line.
-- The current record (RecordStatus 1) comes first, then the latest end and start date. A person with only closed records keeps a key.
one_emp_cur AS (
	SELECT r.Personnel_Number, r.EmployeeKey
	FROM (
		SELECT e.Personnel_Number, e.EmployeeKey
			, ROW_NUMBER() OVER (PARTITION BY e.Personnel_Number
				ORDER BY CASE WHEN e.RecordStatus = 1 THEN 0 ELSE 1 END, e.RecordEffectiveEndDate DESC, e.RecordEffectiveStartDate DESC, e.EmployeeKey) AS rn
		FROM WH_Curated.dbo.mtbl_EDW_DIM_Employee e
	) r
	WHERE r.rn = 1
),
one_emp_tr AS (
	SELECT r.Personnel_Number, r.EmployeeKey
	FROM (
		SELECT e.Personnel_Number, e.EmployeeKey
			, ROW_NUMBER() OVER (PARTITION BY e.Personnel_Number
				ORDER BY CASE WHEN e.RecordStatus = 1 THEN 0 ELSE 1 END, e.RecordEffectiveEndDate DESC, e.RecordEffectiveStartDate DESC, e.EmployeeKey) AS rn
		FROM dbo.tbl_DIM_Employee e
	) r
	WHERE r.rn = 1
),
-- 2026-12-30: one product cross reference row per legacy product and mapped company (branch 2). The same code under company 001 and 002 repeated the budget line.
one_xref_prod AS (
	SELECT r.Apollo_ProductID, r.Map_Company, r.D365_ProductID, r.To_Company_D365
	FROM (
		SELECT x.Apollo_ProductID
			, CASE WHEN x.Company in ('001','002') then '101' WHEN x.Company = '101' THEN '301' WHEN x.Company = '201' THEN '501' WHEN x.Company = '999' THEN '301' else x.Company end AS Map_Company
			, x.D365_ProductID, x.To_Company_D365
			, ROW_NUMBER() OVER (PARTITION BY x.Apollo_ProductID, CASE WHEN x.Company in ('001','002') then '101' WHEN x.Company = '101' THEN '301' WHEN x.Company = '201' THEN '501' WHEN x.Company = '999' THEN '301' else x.Company end
				ORDER BY x.Company, x.D365_ProductID, x.To_Company_D365) AS rn
		FROM WH_Curated.[dbo].[XREF_Product_ID] x
	) r
	WHERE r.rn = 1
),
-- 2026-12-30: legacy standard cost (branch 1). A D365 product can have one cost per legacy product code. One row per product, company and legacy code;
-- Cost_Rows is the number of legacy codes with a cost for the product and company. The join below uses the legacy code only when Cost_Rows is above 1.
one_cost_leg AS (
	SELECT r.StandardCostKey, r.Product_ID, r.CMPNY, r.Legacy_Code
		, COUNT(*) OVER (PARTITION BY r.Product_ID, r.CMPNY) AS Cost_Rows
	FROM (
		SELECT s.StandardCostKey, s.Product_ID, s.CMPNY, trim(s.LegacyProductCode) AS Legacy_Code
			, ROW_NUMBER() OVER (PARTITION BY s.Product_ID, s.CMPNY, trim(s.LegacyProductCode)
				ORDER BY s.TotalCost, s.Direct_Material_Cost_Standard, s.Packaging_Cost_Standard, s.Direct_Labor_Cost_Standard
					, s.Direct_Utility_Cost_Standard, s.Overhead_Warehouse_Cost_Standard, s.Outside_Processing_Cost_Standard, s.StandardCostKey) AS rn
		FROM WH_Curated.dbo.mtbl_EDW_Dim_StandardCost s
		WHERE s.Source <> 'D365FO'
	) r
	WHERE r.rn = 1
)

SELECT b.[CMPNY]
	, b.[SalesLine_Status]
	, b.[DATE]
	, b.[DATEKey]
	, b.[CustomerID]
	, b.[ProductID]
	, b.[CPCID]
	, b.[CPCID_Legacy]

	,'LB' as [Quantity_UoM]
	, b.[Quantity_LBs]  Quantity
	,CONVERT(decimal(38,6), b.[Quantity_LBs]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), b.[Quantity_LBs]) * 0.45359237 as [Quantity_KGs]

	,'USD' as [Currency]
	, b.[Amount]
	, CONVERT(decimal(38,6), b.[Amount])                           as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), b.[Amount])   as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), b.[Amount])   as [Amount_CNY]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0                                                          as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]

	, b.[LegalEntityTranslatedToD365]
	, b.[AccountTranslatedToD365]
	, b.[ProductTranslatedToD365]
	, b.[Source]
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, ISNULL(dpc.ProductKey, -1) ProductKey
	, b.[Legal_EntityKey]
	, b.[EmployeeKey]
	-- 2026-12-08: added CustAcct_EmployeeKey (branch 1, legacy). Sales legacy owner rule (vw_EDW_Fact_Sales): account dimension Salesman_ID first, then the legacy owner, else -1.
	, COALESCE(leg_de2.EmployeeKey, leg_deo.EmployeeKey, -1) CustAcct_EmployeeKey
	, b.[MarketSegmentationKey]
	, COALESCE(dsc.StandardCostKey, -1) StandardCostKey

FROM WH_Curated.dbo.tbl_legacy_budget_data b


 left join WH_Curated.[dbo].[XREF_Product_ID] X 
	ON b.ProductID = x.Apollo_ProductID  
	  AND b.Cmpny = CASE WHEN x.Company in ('001','002') then '101' 
						 WHEN x.Company = '101' THEN '301'  
						 WHEN x.Company = '201' THEN '501'
						 WHEN x.Company = '999' THEN '301'
						 else x.Company end
	  --AND case when b.Cmpny = '002' then '001' else b.Cmpny end = X.Company  --case statement not used as the XRef has the legacy company values = X.Company

 left join WH_Curated.[dbo].[XREF_Customer_ID] y 
	ON b.CustomerID = y.Apollo_CustomerID 
	  AND b.Cmpny = CASE WHEN y.Company in ('001','002') then '101' 
						 WHEN y.Company = '101' THEN '301'  
						 WHEN y.Company = '201' THEN '501'
						 WHEN y.Company = '999' THEN '301'
						 else y.Company end

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_Account dcc
	ON coalesce(y.D365_CustomerID, b.[CustomerID])  = dcc.Customer_ID
		AND b.Cmpny = dcc.CMPNY
		AND dcc.RecordStatus=1

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_Product dpc
	ON coalesce(x.D365_ProductID, b.ProductID) = dpc.Product_ID
		AND coalesce(x.To_Company_D365,b.cmpny) = dpc.CMPNY
		--AND b.Cmpny = dpc.CMPNY
		AND dpc.Record_Status=1



---- ---- TXN-BASIS RATE JOINS (FROM SL.currencycode) ---- ----
LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Default global rate'
		AND b.[DATE] between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Default global rate'
		AND b.[DATE] between erTxnCNY.validfrom and erTxnCNY.validto
		
--LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dp
--	ON b.[ProductKey] = dp.ProductKey
		
-- 2026-12-30: one cost row per budget line. With one legacy cost for the product the join is as before. With several, the legacy code after '---'
-- in CPCID_Legacy must equal the cost's legacy code; no match gives -1. The filter Source <> 'D365FO' is now inside one_cost_leg.
LEFT JOIN one_cost_leg dsc
	ON b.[ProductID] = dsc.Product_ID
		AND b.CMPNY = dsc.CMPNY
		--AND dp.DefaultInventorySiteID = dsc.siteid
		AND (dsc.Cost_Rows = 1
			OR (CHARINDEX('---', trim(b.CPCID_Legacy)) > 0
				AND SUBSTRING(trim(b.CPCID_Legacy), CHARINDEX('---', trim(b.CPCID_Legacy)) + 3, 8000) = dsc.Legacy_Code))

-- 2026-12-08: joins for CustAcct_EmployeeKey (branch 1). Sales legacy owner rule: de2 = account dimension Salesman_ID -> employee; deo = legacy account (tbl_DIM_Accounts) -> vw_Legacy_Salesman_Resolution -> employee. CustTable is not read for legacy rows, as in Sales.
LEFT JOIN own_emp_cur leg_de2
	ON dcc.Salesman_ID = leg_de2.Personnel_Number

LEFT JOIN own_lda leg_lda
	ON b.CustomerID = leg_lda.CustomerID
		AND b.CMPNY = leg_lda.Map_Company

LEFT JOIN own_emp_cur leg_deo
	ON leg_lda.Owner_Personnel_Number = leg_deo.Personnel_Number
		--AND b.[DATE] between dsc.activationdate and dsc.enddate --dsc.RecordEffectiveStartDate and dsc.RecordEffectiveEndDate


union all

SELECT CONVERT(varchar(20), b.CMPNY) CMPNY
	, 'Budget 2026' SalesLine_Status
	, CONVERT(datetime2(3),convert(char(8), b.DateKey),112) as DATE
	, b.DATEKey
	--, b.CustomerID
	--, b.ProductID

	,COALESCE(y.D365_CustomerID, b.CustomerID)  as CustomerID

	,COALESCE(x.D365_ProductID, case when trim(b.ProductID)='NULL' then NULL ELSE b.ProductID end) as [ProductID]

	, b.Cmpny 
			+'-'+ COALESCE(y.D365_CustomerID, b.CustomerID, 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID/*, b.Product*/, case when trim(b.ProductID)='NULL' then NULL ELSE b.ProductID end, 'Unknown Product') 	CPCID
	, b.CPCID CPCID_Legacy

	,'LB' as [Quantity_UoM]
	, b.[Quantity_LBs]  Quantity
	,CONVERT(decimal(38,6), b.[Quantity_LBs]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), b.[Quantity_LBs]) * 0.45359237 as [Quantity_KGs]

	,'USD' as [Currency]
	, b.[Amount]
	, CONVERT(decimal(38,6), b.[Amount])                           as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), b.[Amount])   as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), b.[Amount])   as [Amount_CNY]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0                                                          as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]

	, CASE WHEN dle.Legal_EntityKey = -1 THEN 'No' ELSE 'Yes' END LegalEntityTranslatedToD365
	, CASE WHEN y.D365_CustomerID is null THEN 'No' ELSE 'Yes' END AccountTranslatedToD365
	, CASE WHEN x.D365_ProductID is null THEN 'No' ELSE 'Yes' END ProductTranslatedToD365
	, 'Budget 2026' Source
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, ISNULL(dpc.ProductKey, -1) ProductKey
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	, COALESCE(/*de2.EmployeeKey,*/ de.EmployeeKey, -1) as EmployeeKey
	-- 2026-12-08: added CustAcct_EmployeeKey (branch 2, Budget_2026). Main contact of the mapped D365 account, else -1.
	, ISNULL(bud_dect.EmployeeKey, -1) CustAcct_EmployeeKey
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	, COALESCE(dsc.StandardCostKey, -1) StandardCostKey

FROM WH_Raw.dbo.Budget_2026 b

-- 2026-12-30: one cross reference row per product and company (one_xref_prod).
 left join one_xref_prod X 
	ON b.ProductID = x.Apollo_ProductID  
	  AND b.Cmpny = x.Map_Company
	  --AND case when b.Cmpny = '002' then '001' else b.Cmpny end = X.Company  --case statement not used as the XRef has the legacy company values = X.Company

 left join WH_Curated.[dbo].[XREF_Customer_ID] y 
	ON b.CustomerID = y.Apollo_CustomerID 
	  AND b.Cmpny = CASE WHEN y.Company in ('001','002') then '101' 
						 WHEN y.Company = '101' THEN '301'  
						 WHEN y.Company = '201' THEN '501'
						 WHEN y.Company = '999' THEN '301'
						 else y.Company end

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_Account dcc
	ON coalesce(y.D365_CustomerID, b.[CustomerID])  = dcc.Customer_ID
		AND b.Cmpny = dcc.CMPNY
		AND dcc.RecordStatus=1

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_Product dpc
	ON coalesce(x.D365_ProductID, b.ProductID) = dpc.Product_ID
		AND coalesce(x.To_Company_D365,b.cmpny) = dpc.CMPNY
		--AND b.Cmpny = dpc.CMPNY
		AND dpc.Record_Status=1

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_Legal_Entity dle
	ON b.Cmpny = dle.CMPNY
		AND dle.RecordStatus=1

-- 2026-12-30: one employee row per personnel number (one_emp_cur).
LEFT JOIN one_emp_cur de
	ON dcc.Salesman_ID = de.Personnel_Number

LEFT JOIN WH_Curated.dbo.mtbl_EDW_DIM_MarketSegmentation dmsc
	ON coalesce(y.D365_CustomerID, b.[CustomerID]) = dmsc.CustomerID
		AND coalesce(x.D365_ProductID, b.ProductID) = dmsc.ProductID
		AND b.Cmpny = dmsc.CMPNY
		AND dmsc.RecordStatus=1

---- ---- TXN-BASIS RATE JOINS (FROM SL.currencycode) ---- ----
LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Default global rate'
		AND CONVERT(datetime2(3),convert(char(8), b.DateKey),112) between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Default global rate'
		AND CONVERT(datetime2(3),convert(char(8), b.DateKey),112) between erTxnCNY.validfrom and erTxnCNY.validto
		
LEFT JOIN WH_Curated.dbo.mtbl_EDW_Dim_StandardCost dsc
	ON COALESCE(x.D365_ProductID, case when trim(b.ProductID)='NULL' then NULL ELSE b.ProductID  end) = dsc.Product_ID
		AND CONVERT(varchar(20), b.CMPNY) = dsc.CMPNY
		AND dpc.DefaultInventorySiteID = dsc.siteid
		AND CONVERT(datetime2(3),convert(char(8), b.DateKey),112) between dsc.activationdate and dsc.enddate --dsc.RecordEffectiveStartDate and dsc.RecordEffectiveEndDate

-- 2026-12-08: joins for CustAcct_EmployeeKey (branch 2). Main contact of the mapped D365 account (CustTable.maincontactworker -> hcmworker.personnelnumber -> tbl_DIM_Employee, RecordStatus = 1). A budget row has no sales order, so there is no second choice. Account and company are the ones the dcc join above uses.
LEFT JOIN own_ct bud_ct
	ON COALESCE(y.D365_CustomerID, b.[CustomerID]) COLLATE Latin1_General_100_CI_AS_KS_WS_SC_UTF8 = bud_ct.accountnum COLLATE Latin1_General_100_CI_AS_KS_WS_SC_UTF8
		AND b.Cmpny COLLATE Latin1_General_100_CI_AS_KS_WS_SC_UTF8 = bud_ct.dataareaid COLLATE Latin1_General_100_CI_AS_KS_WS_SC_UTF8

LEFT JOIN own_hcm bud_hcm
	ON bud_ct.maincontactworker = bud_hcm.recid

LEFT JOIN own_emp_tr bud_dect
	ON bud_hcm.personnelnumber = bud_dect.Personnel_Number


union all



select 
b.CMPNY
, b.Model +' '+ CONVERT(CHAR(4), year(b.[Date])) SalesLine_Status
, b.[Date]
, b.DateKey
, b.Customer_Account CustomerID
, b.Item_Number ProductID
, b.CMPNY+'-'+b.Customer_Account+'-'+b.Item_Number CPCID
, NULL CPCID_Legacy  --ask Kevin if the Legacy value is needed
, b.Unit Quantity_UoM
, b.Sales_Quantity Quantity
, b.Sales_Quantity_LBs Quantity_LBs
, b.Sales_Quantity_KGs Quantity_KGs
, b.Sales_Currency Currency
, b.Amount
, b.Amount_USD
, b.Amount_EUR
, b.Amount_CNY
, b.Txn_USD_Rate_Missing
, b.Txn_EUR_Rate_Missing
, b.Txn_CNY_Rate_Missing
, 'Yes' [LegalEntityTranslatedToD365]
, 'Yes' [AccountTranslatedToD365]
, 'Yes' [ProductTranslatedToD365]
, 'D365FO' Source
, b.[CustomerKey]
, b.[ProductKey]
, b.[Legal_EntityKey]
, ISNULL(de.EmployeeKey, -1) [EmployeeKey]
-- 2026-12-08: added CustAcct_EmployeeKey (branch 3). Carried from tbl_ForecastSales (same owner definition as Sales), no join here.
, b.CustAcct_EmployeeKey
, ISNULL(dmsc.MarketSegmentationKey, -1) [MarketSegmentationKey]
, ISNULL(dsc.StandardCostKey, -1) [StandardCostKey]
from tbl_ForecastSales b 


LEFT JOIN dbo.tbl_DIM_Customer dcc
	ON b.Customer_Account  = dcc.Customer_ID
		AND b.Cmpny = dcc.CMPNY
		AND dcc.RecordStatus=1

-- 2026-12-30: one employee row per personnel number (one_emp_tr).
LEFT JOIN one_emp_tr de
	ON dcc.Salesman_ID = de.Personnel_Number

LEFT JOIN dbo.tbl_DIM_MarketSegmentation dmsc
	ON b.Customer_Account = dmsc.CustomerID
		AND b.Item_Number = dmsc.ProductID
		AND b.Cmpny = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN dbo.tbl_DIM_Product dpc
	ON b.Item_Number = dpc.Product_ID
		AND b.Cmpny = dpc.CMPNY
		AND dpc.RecordStatus=1
		
LEFT JOIN dbo.tbl_Dim_StandardCost dsc
	ON b.Item_Number = dsc.Product_ID
		AND b.CMPNY = dsc.CMPNY
		AND dpc.DefaultInventorySiteID = dsc.siteid
		AND b.[Date] between dsc.activationdate and dsc.enddate --dsc.RecordEffectiveStartDate and dsc.RecordEffectiveEndDate
where model = 'Budget'
GO


