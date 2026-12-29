

CREATE OR ALTER         view [dbo].[vw_EDW_Fact_Sales] as  
SELECT f.[RecordID]
	,f.[CMPNY]
	,f.[SalesLine_Status]
	,f.[DATE]
	,f.[DATEKey]
	,f.[OrderDate]
	,f.[OrderDateKey]
	,f.[SalesLine_RequestedShipDate]
	,f.[SalesLine_RequestedShipDateKey]
	,f.[SalesLine_ShipDate]
	,f.[SalesLine_ShipDateKey]
	,f.[SalesLine_DeliveryDate]
	,f.[SalesLine_DeliveryDateKey]

	,f.[Legal_Entity_ID]
	,f.[CustomerID]
	,f.[InvoiceAccount]
	,TRIM(f.[ProductID]) AS [ProductID]

	,f.[CPCID]
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	,f.[InvoiceNo]
	,f.[Customer_Order_Number]
	,f.[Quantity]
	,f.[Quantity_UoM]
	,f.[Quantity_LBs]
	,f.[Quantity_KGs]
	,f.[Volume]
	,f.[Volume_UoM]
	,f.[Price]
	,f.[Currency]
	,f.[Amount]
	,f.[InvoiceDate]
	,f.[InvoiceDateKey]
	,f.[Amount_Currency]
	,f.[remainsalesfinancial]
	,f.[remainsalesphysical]
	,f.[Remain_Sales_Financial_Quantity_LBs]
	,f.[Remain_Sales_Financial_Quantity_KGs]
	,f.[Remain_Sales_Physical_Quantity_LBs]
	,f.[Remain_Sales_Physical_Quantity_KGs]
	,f.[Returned_Quantity]
	,f.[Returned_Quantity_LBS]
	,f.[Returned_Quantity_KGS]
	,f.[Returned_Amount]
	,f.[SalesLine_Salesman_ID]
	,f.[Customer_Salesman_ID]
	--,f.[Total_Direct_Cost_Standard]
	--,f.[Total_Overhead_Cost_Standard]
	--,f.[Packaging_Cost_Standard]
	--,f.[TotalCost]
	,CONVERT(varchar(50), f.[Source]) AS [Source]
	,f.[HistoricCustomerKey]
	,f.[CustomerKey]
	,f.[HistoricInvoiceCustomerKey]
	,f.[InvoiceCustomerKey]
	,f.[HistoricProductKey]
	,f.[ProductKey]
	,f.[StandardCostKey]
	,f.[Legal_EntityKey]
	,f.[SiteKey]
	,f.[SalesLine_EmployeeKey]
	,f.[CustAcct_EmployeeKey]
	,f.[SalesTaker_EmployeeKey]
	,f.[WarehouseKey]
	,f.[SalesOrderKey]
	,f.[OnHold]
	,f.[OrderOnHold]
	,f.[HoldCode]
	,f.[HoldReasonCode]
	,f.[SalesOrderLineNumber]
	,f.[SalesLineCreatedDate]
	,f.[SalesLineCreatedDateKey]
	--,f.[HistoricMarketSegmentationKey]  --Per Kevin Y 2026-02-02 historic value not needed
	,f.[MarketSegmentationKey]
	,f.[PurchaseOrderFormNumber]
	,f.[DeliveryAddressKey]

	,f.[CPCID]	CPCID2
	,TRIM(f.[ProductID]) AS [ProductID2]

	, dpc.IsPhantom  IsPhantom2

	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, f.[Txn_Source_Currency]
	, f.[Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, f.[SalesPrice_USD]
	, f.[SalesPrice_EUR]
	, f.[SalesPrice_CNY]
	-- Txn basis: Amount (base f.[Amount])
	, f.[Amount_USD]
	, f.[Amount_EUR]
	, f.[Amount_CNY]
	-- Txn basis: Returned_Amount (base f.[Returned_Amount])
	, f.[Returned_Amount_USD]
	, f.[Returned_Amount_EUR]
	, f.[Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base f.[Total_Direct_Cost_Standard])
	--, f.[Total_Direct_Cost_Standard_USD]
	--, f.[Total_Direct_Cost_Standard_EUR]
	--, f.[Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base f.[Total_Overhead_Cost_Standard])
	--, f.[Total_Overhead_Cost_Standard_USD]
	--, f.[Total_Overhead_Cost_Standard_EUR]
	--, f.[Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base f.[Packaging_Cost_Standard])
	--, f.[Packaging_Cost_Standard_USD]
	--, f.[Packaging_Cost_Standard_EUR]
	--, f.[Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base f.[TotalCost])
	--, f.[TotalCost_USD]
	--, f.[TotalCost_EUR]
	--, f.[TotalCost_CNY]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, f.[InvoiceLineAmount]
--	, f.[InvoiceLineAmount_USD]
--	, f.[InvoiceLineAmount_EUR]
--	, f.[InvoiceLineAmount_CNY]
--	, f.[InvoiceLineAmountMST]
--	, f.[InvoiceCurrency_Code]
--	, f.[InvoiceSalesUnit]
--	, f.[InvoiceQty]
--	, f.[InvoiceQuantity_LBs]
--	, f.[InvoiceQuantity_KGs]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, f.[Txn_USD_Rate_Missing]
	, f.[Txn_EUR_Rate_Missing]
	, f.[Txn_CNY_Rate_Missing]
	, f.[Cost_USD_Rate_Missing]
	, f.[Cost_EUR_Rate_Missing]
	, f.[Cost_CNY_Rate_Missing]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, f.[InvoiceTxn_USD_Rate_Missing]
--	, f.[InvoiceTxn_EUR_Rate_Missing]
--	, f.[InvoiceTxn_CNY_Rate_Missing]



FROM [dbo].[tbl_Fact_Sales]  f
LEFT JOIN mtbl_EDW_DIM_Product dpc
	ON f.ProductID = dpc.Product_ID
		and	f.CMPNY = dpc.CMPNY
		AND dpc.Record_Status=1


Union ALL

     SELECT  ABS(CAST(CAST(
                HASHBYTES('SHA2_256', 
                    CONCAT(
                        CAST(NEWID() AS VARCHAR(36)), '|'
                        ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                        ,CAST(NEWID() AS VARCHAR(36)), '|'
                        -- Add row-specific data for extra uniqueness
                        ,CAST(s.CMPNY AS VARCHAR(100))
                    )
                ) AS BINARY(8)) AS BIGINT))  AS ID
	,CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end AS CMPNY
	--,CASE WHEN s.Cmpny in ('001','002') then '101' 
	--	 WHEN s.Cmpny = '101' THEN '301'  
	--	 --WHEN s.CMPNY = '999' THEN 'need mapping'
	--	 else s.Cmpny end AS CMPNY

	,CASE WHEN RecordType = 'Open Order' then 'Open' WHEN RecordType = 'Closed Order' then 'Invoiced' else RecordType end as [SalesLine_Status]
	,COALESCE(case when [InvoiceDate]<'01/01/1900' then '01/01/1900' else [InvoiceDate] end, /*SL.shippingdaterequested,*/ [OrderDate]) 	DATE
	,convert(int, convert(char(8),COALESCE([InvoiceDate], /*SL.shippingdaterequested,*/ [OrderDate]),112))	DATEKey
	,[OrderDate]
	,convert(int, convert(char(8),[OrderDate],112)) as [OrderDateKey]
	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	,convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	,isnull(case when ShipDate<'01/01/1900' then '01/01/1900' else ShipDate end, '01/01/1900') as [SalesLine_ShipDate]
	,convert(int, convert(char(8),case when ShipDate<'01/01/1900' then '01/01/1900' else ShipDate end,112)) as [SalesLine_ShipDateKey]

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

	
	,CASE WHEN s.Cmpny='001' then '101' else s.Cmpny end as [Legal_Entity_ID]
	,COALESCE(y.D365_CustomerID, s.CustomerID)  as CustomerID
	,null as [InvoiceAccount]
	----,x.D365_ProductID as [ProductID]  ----replaced with coalesce code below
	,COALESCE(x.D365_ProductID, s.Product) as [ProductID]

	----,[CPCID]  ----replaced with CASE logic code below
	,CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end
			+'-'+ COALESCE(y.D365_CustomerID, s.CustomerID, 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, s.Product, 'UnknownProduct') 	CPCID
		 --,CASE WHEN s.Cmpny in ('001','002') then '101' 
		 --WHEN s.Cmpny = '101' THEN '301'  
		 --else s.Cmpny end
			--+'-'+ COALESCE(y.D365_CustomerID, s.CustomerID, 'UnknownCustomer')
			--+'-'+ COALESCE(x.D365_ProductID, s.Product, 'UnknownProduct') 	CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	,[Invoice No] as [InvoiceNo]
	,[Order No] as [Customer_Order_Number]
	,[Volume] as [Quantity]
	,'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Volume]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Volume]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'USD' as [Currency]
	,CONVERT(decimal(38,6), [Revenue]) AS [Amount]
	,isnull(case when [InvoiceDate]<'01/01/1900' then '01/01/1900' else [InvoiceDate] end, '01/01/1900') AS [InvoiceDate]
	,convert(int, convert(char(8),case when [InvoiceDate]<'01/01/1900' then '01/01/1900' else [InvoiceDate] end,112)) as [InvoiceDateKey]
	,null as [Amount_Currency]
	,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
    ,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), DirectCostPerPound) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), OverheadCostPerPound) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), DirectCostPerPound) + CONVERT(decimal(38,4), OverheadCostPerPound) as [TotalCost]
	,CONVERT(varchar(50), s.[Source]) AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, ISNULL(dp.ProductKey, -1) HistoricProductKey
	, ISNULL(dpc.ProductKey, -1) ProductKey
	, ISNULL(dsc.StandardCostKey, -1) as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	, ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	,[OrderDate] [SalesLineCreatedDate]
	,convert(int, convert(char(8),[OrderDate],112)) as [SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
			CASE WHEN s.Cmpny in ('001','002') then '101' 
			 WHEN s.Cmpny = '101' THEN '301'  
			 WHEN s.Cmpny = '201' THEN '501'
			 WHEN s.CMPNY = '999' THEN '301'
			 else s.Cmpny end
				+'-'+ COALESCE(y.D365_CustomerID, s.CustomerID, 'UnknownCustomer')
				+'-'+ s.Product 
		ELSE 
			CASE WHEN s.Cmpny in ('001','002') then '101' 
			 WHEN s.Cmpny = '101' THEN '301'  
			 WHEN s.Cmpny = '201' THEN '501'
			 WHEN s.CMPNY = '999' THEN '301'
			 else s.Cmpny end
				+'-'+ COALESCE(y.D365_CustomerID, s.CustomerID, 'UnknownCustomer')
				+'-'+ COALESCE(x.D365_ProductID, s.Product, 'UnknownProduct')
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN s.Product   
			ELSE COALESCE(x.D365_ProductID, s.Product)
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'USD' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, CONVERT(decimal(38,6), [Revenue]) as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Revenue]) as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Revenue]) as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,6), [Revenue]) [InvoiceLineAmount]
--	, CONVERT(decimal(38,6), [Revenue]) as [InvoiceLineAmount_USD]
--	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Revenue]) as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Revenue]) as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'USD' [InvoiceCurrency_Code]
--	,'LB' as [InvoiceSalesUnit]
--	,[Volume] as [InvoiceQty]
--	,CONVERT(decimal(38,6), [Volume]) as [InvoiceQuantity_LBs]
--	,CONVERT(decimal(38,6), [Volume]) * 0.45359237 as [InvoiceQuantity_KGs]


	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0 as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, 0 as [InvoiceTxn_USD_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

FROM [dbo].[legacy_tbl_Fact_Sales] s

 left join [dbo].[XREF_Product_ID] X 
	ON s.Product = x.Apollo_ProductID  
	  AND s.Cmpny = X.Company

 left join [dbo].[XREF_Customer_ID] y 
	ON s.CustomerID = y.Apollo_CustomerID 
	  AND s.Cmpny = y.Company



LEFT JOIN mtbl_EDW_DIM_Account dc
	ON coalesce(y.D365_CustomerID, s.[CustomerID])  = dc.Customer_ID
		--AND CASE WHEN s.Cmpny='001' then '101' else s.Cmpny end = dc.CMPNY
		AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end = dc.CMPNY
		AND s.[OrderDate] between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	ON coalesce(y.D365_CustomerID, s.[CustomerID])  = dcc.Customer_ID
		--AND CASE WHEN s.Cmpny='001' then '101' else s.Cmpny end = dc.CMPNY
		AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end = dcc.CMPNY
		AND dcc.RecordStatus=1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
--	ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN s.Cmpny in ('001','002') then '101' 
--		 WHEN s.Cmpny = '101' THEN '301'  
--		 WHEN s.Cmpny = '201' THEN '501'
--		 WHEN s.CMPNY = '999' THEN '301'
--		 else s.Cmpny end) = dp.CMPNY
--		AND s.[OrderDate] between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end) = dp.CMPNY
		AND s.[OrderDate] between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND s.[OrderDate] between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
--	ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN s.Cmpny in ('001','002') then '101' 
--		 WHEN s.Cmpny = '101' THEN '301'  
--		 WHEN s.Cmpny = '201' THEN '501'
--		 WHEN s.CMPNY = '999' THEN '301'
--		 else s.Cmpny end) = dpc.CMPNY
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end) = dpc.CMPNY
		AND dpc.Record_Status=1
		AND dpc.rn = 1
		 
-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = CASE WHEN s.Cmpny in ('001','002') then '101' WHEN s.Cmpny = '101' THEN '301' WHEN s.Cmpny = '201' THEN '501' WHEN s.CMPNY = '999' THEN '301' else s.Cmpny end
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(s.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end = dle.CMPNY
		AND dle.RecordStatus=1

LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON CASE 
				WHEN s.Warehouse IN ('','n.a.','Not Applicable','Not Available') THEN 'UNKNOWN'
				WHEN s.Cmpny in ('001','002') then '101' 
				WHEN s.Cmpny = '101' THEN '301'  
				WHEN s.Cmpny = '201' THEN '501'
				WHEN s.CMPNY = '999' THEN '301'
				else s.Cmpny 
		end  = dw.CMPNY
		AND CASE 
				WHEN Warehouse IN ('','n.a.') THEN 'not applicable'
				ELSE Warehouse
			END = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON s.[CustomerID] = lda.CustomerID
		--AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		-- WHEN s.Cmpny = '101' THEN '301'  
		-- WHEN s.Cmpny = '201' THEN '501'
		-- WHEN s.CMPNY = '999' THEN '301'
		-- else s.Cmpny end = lda.CMPNY
		AND s.Cmpny = lda.CMPNY
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number



--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1



--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON coalesce(y.D365_CustomerID, s.[CustomerID]) = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND coalesce(x.D365_ProductID, s.Product) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CASE WHEN s.Cmpny in ('001','002') then '101'   --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN s.Cmpny = '101' THEN '301'    --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN s.Cmpny = '201' THEN '501'  --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN s.CMPNY = '999' THEN '301'  --Per Kevin Y 2026-02-02 historic value not needed
--		 else s.Cmpny end = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND [OrderDate] between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
	ON coalesce(y.D365_CustomerID, s.[CustomerID]) = dmsc.CustomerID
		AND coalesce(x.D365_ProductID, s.Product) = dmsc.ProductID
		AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN mtbl_EDW_DIM_StandardCost dsc
	ON s.Product = dsc.LegacyProductCode
		--AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		-- WHEN s.Cmpny = '101' THEN '301'  
		-- WHEN s.Cmpny = '201' THEN '501'
		-- WHEN s.CMPNY = '999' THEN '301'
		-- else s.Cmpny end = dsc.CMPNY
		AND dsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND isnull(case when [InvoiceDate]<'01/01/1900' then '01/01/1900' else [InvoiceDate] end, '01/01/1900') 
			between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND isnull(case when [InvoiceDate]<'01/01/1900' then '01/01/1900' else [InvoiceDate] end, '01/01/1900') 
			between erTxnCNY.validfrom and erTxnCNY.validto


WHERE s.Source NOT IN ('BRILJANT', 'TEDA', 'Imputed Data') --Exclude these sources entirely   --  'tbl_Archive_Fact_Sales'   Corby 1/23
    AND NOT (s.RecordType = 'Open Order' AND s.Source = 'US (Core) RESULTS') --Exclude Open Orders from US Core
	AND NOT (s.RecordType IN ('Budget 2024','Budget 2025') )
--AND Cast([InvoiceDate] AS DATE) between '2023-01-01' and '2023-12-31'
----------
union all
----------

-----------------------------------------------------------------------------
-- Section 1A: Current Year - BVBA [Closed Order]
-----------------------------------------------------------------------------

SELECT  ABS(CAST(CAST(
        HASHBYTES('SHA2_256', 
            CONCAT(
                CAST(NEWID() AS VARCHAR(36)), '|'
                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                ,CAST(NEWID() AS VARCHAR(36)), '|'
                -- Add row-specific data for extra uniqueness
                ,CAST(f.[Order No] AS VARCHAR(100))
            )
        ) AS BINARY(8)) AS BIGINT))  AS ID
	, CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end  Cmpny
	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
	, 'Invoiced' AS [SalesLine_Status]
	, CONVERT(datetime2(6), COALESCE(
					case when CONVERT(datetime2(6), [Invoice Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
					,case when CONVERT(datetime2(6), [Ship Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
					, [Ord Date])) 	DATE
	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(
					case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
					,case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
					, [Ord Date])),112))	DATEKey
	, CONVERT(datetime2(6), [Ord Date] ) AS OrderDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	OrderDateKey
	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	, case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end AS ShipDate
	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end,112))	ShipDateKey

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end AS InvoiceDate
--	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end,112))	InvoiceDateDateKey

	

	,CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end as [Legal_Entity_ID]
--  , 'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6) as CustomerID -- KY 4/8/26
--	, 'A'+f.Cmpny+trim([Customer No])+'000000' as CustomerID -- KY 6/15/26
	, COALESCE(y.D365_CustomerID, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6)) as CustomerID
	, null as [InvoiceAccount]
	, COALESCE(x.D365_ProductID, f.Product)  ProductID
	----,[CPCID]  ----replaced with CASE logic code below
	,CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end
			+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 	CPCID
	----, 'A' + Trim(f.Cmpny) + Trim([Customer No]) + Trim([Ship To No]) + '---' + Trim(f.Product) AS CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, [Invoice No]  InvoiceNo
	, [Order No]  Customer_Order_Number
	, [Lbs Shipped] as [Quantity]
	, 'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Lbs Shipped]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Lbs Shipped]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'EUR' as [Currency]
	,CONVERT(decimal(38,2), Extension) /*  * ddf.Rate*/ as Amount  --Cmmented the * ddf.Rate so this value is reported in original EUR currency per Kevin Y. 2026-07-22 
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]
	,null as [Amount_Currency]
	,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [TotalCost]
	,CONVERT(varchar(50),'BRILJANT') AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
	,-1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	,ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	, CONVERT(datetime2(6), [Ord Date] ) AS [SalesLineCreatedDate]
	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	[SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
			CASE WHEN f.Cmpny in ('001','002') then '101' 
				 WHEN f.Cmpny = '101' THEN '301'  
				 WHEN f.Cmpny = '201' THEN '501'
				 WHEN f.CMPNY = '999' THEN '301'
				 else f.Cmpny end
					+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
					+'-'+ Trim(f.Product) 
		ELSE 
			CASE WHEN f.Cmpny in ('001','002') then '101' 
				 WHEN f.Cmpny = '101' THEN '301'  
				 WHEN f.Cmpny = '201' THEN '501'
				 WHEN f.CMPNY = '999' THEN '301'
				 else f.Cmpny end
					+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
					+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN f.Product   
			ELSE COALESCE(x.D365_ProductID, f.Product)
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'EUR' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [Amount_USD]
	, CONVERT(decimal(38,2), Extension)                           as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,2), Extension) [InvoiceLineAmount]
--	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_USD]
--	, CONVERT(decimal(38,2), Extension)                           as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'EUR' [InvoiceCurrency_Code]
--	,'LB' as [InvoiceSalesUnit]
--	,[Lbs Shipped] as [InvoiceQty]
--	,CONVERT(decimal(38,6), [Lbs Shipped]) as [InvoiceQuantity_LBs]
--	,CONVERT(decimal(38,6), [Lbs Shipped]) * 0.45359237 as [InvoiceQuantity_KGs]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_USD_Rate_Missing]
	, 0 as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_USD_Rate_Missing]
--	, 0 as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

FROM tbl_RESULTSSLSBYYR_BVBA f

left join mtbl_EDW_Dim_Date_Forex ddf on f.[Invoice Date] = ddf.date 

 left join [dbo].[XREF_Product_ID] X 
	ON f.Product = x.Apollo_ProductID  
	  AND f.Cmpny = X.Company
	  

 left join [dbo].[XREF_Customer_ID] y 
	----ON f.[Customer No] = y.Apollo_CustomerID 
	ON 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = y.Apollo_CustomerID
	  AND f.Cmpny = y.Company

	  
LEFT JOIN mtbl_EDW_DIM_Account dc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
--	ON f.[Customer No]  = dc.Customer_ID
--	ON 'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No]  as varchar(6)),6) = dc.Customer_ID -- KY 4/8/26
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dc.Customer_ID -- KY 6/15/26
--	ON 'A' + f.Cmpny 
--       + TRIM(f.[Customer No])
--       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dc.Customer_ID
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dc.Customer_ID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dc.CMPNY
		AND CONVERT(datetime2(6), [Ord Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
--	ON f.[Customer No]  = dc.Customer_ID
--	ON'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6) = dcc.Customer_ID -- KY 4/8/26
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dcc.Customer_ID -- KY 6/15/26
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dcc.Customer_ID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dcc.CMPNY
		AND dcc.RecordStatus=1


--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
--	ON COALESCE(x.D365_ProductID, f.Product) = dp.Product_ID
--		AND COALESCE(X.To_Company_D365, 
--		CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dp.CMPNY
--		AND CONVERT(datetime2(6), [Ord Date] ) between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	ON COALESCE(x.D365_ProductID, f.Product) = dp.Product_ID
		AND COALESCE(X.To_Company_D365, 
		CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dp.CMPNY
		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND CONVERT(datetime2(6), f.[Ord Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp2
--	ON COALESCE(x.D365_ProductID, f.Product) = dp2.Search_Name
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dp2.CMPNY
--		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp2.Start_Date and dp2.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp2
	ON COALESCE(x.D365_ProductID, f.Product) = dp2.Search_Name
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dp2.CMPNY
		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp2.Start_Date and dp2.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Search_Name = dp2.Search_Name
			  AND p.CMPNY = dp2.CMPNY
			  AND CONVERT(datetime2(6), f.[Ord Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp2.Start_Date
			       OR (p.Start_Date = dp2.Start_Date AND p.ProductKey > dp2.ProductKey)))
		AND dp.ProductKey IS NULL

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
--	ON COALESCE(x.D365_ProductID, f.Product) = dpc.Product_ID
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dpc.CMPNY
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	ON COALESCE(x.D365_ProductID, f.Product) = dpc.Product_ID
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dpc.CMPNY
		AND dpc.Record_Status=1
		AND dpc.rn = 1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc2
--	ON COALESCE(x.D365_ProductID, f.Product) = dpc2.Search_Name
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dpc2.CMPNY
--		AND dpc2.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Search_Name, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc2
	ON COALESCE(x.D365_ProductID, f.Product) = dpc2.Search_Name
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dpc2.CMPNY
		AND dpc2.Record_Status=1
		AND dpc2.rn = 1
		AND dpc.ProductKey IS NULL

-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = CASE WHEN f.Cmpny in ('001','002') then '101' WHEN f.Cmpny = '101' THEN '301' WHEN f.Cmpny = '201' THEN '501' WHEN f.CMPNY = '999' THEN '301' else f.Cmpny end
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(f.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dle.CMPNY
		AND dle.RecordStatus=1


LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON CASE 
				WHEN f.Warehouse IN ('','n.a.','Not Applicable','Not Available') THEN 'UNKNOWN'
				WHEN f.Cmpny in ('001','002') then '101' 
				WHEN f.Cmpny = '101' THEN '301'  
				WHEN f.Cmpny = '201' THEN '501'
				WHEN f.CMPNY = '999' THEN '301'
				ELSE f.Cmpny 
			END  = dw.CMPNY
		AND CASE 
				WHEN f.Warehouse IN ('','n.a.') THEN 'not applicable'
				ELSE f.Warehouse
			END = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = lda.CustomerID
		AND f.Cmpny = lda.CMPNY
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number

--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1

--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND COALESCE(x.D365_ProductID, f.Product) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CASE WHEN f.Cmpny in ('001','002') then '101'   --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.Cmpny = '101' THEN '301'    --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.Cmpny = '201' THEN '501'  --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.CMPNY = '999' THEN '301'  --Per Kevin Y 2026-02-02 historic value not needed
--		 else f.Cmpny end = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CONVERT(datetime2(6), [Ord Date] ) between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
--	ON 'A' + f.Cmpny 
--       + TRIM(f.[Customer No])
--       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dmsc.CustomerID
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dmsc.CustomerID
		AND COALESCE(x.D365_ProductID, f.Product) = dmsc.ProductID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnUSD
	ON erTxnUSD.fromcurrencycode = 'EUR'
		AND erTxnUSD.tocurrencycode   = 'USD'
		AND erTxnUSD.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end 
			between erTxnUSD.validfrom and erTxnUSD.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'EUR'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end 
			between erTxnCNY.validfrom and erTxnCNY.validto


--LEFT OUTER JOIN vw360_Dim_Account
--	ON 'A' + f.Cmpny + f.[Customer No] + f.[Ship To No] = vw360_Dim_Account.CustomerID
--LEFT OUTER JOIN vw360_Dim_Product
--	ON f.Product = vw360_Dim_Product.Product_Code

WHERE [Customer No] NOT LIKE 'SHAM%'
	AND Cast([Invoice Date] AS DATE) >= '2026-01-01'  
----------
union all
----------

-----------------------------------------------------------------------------
-- Section 1B: Current Year - TEDA [Closed Order]
-----------------------------------------------------------------------------

SELECT  ABS(CAST(CAST(
        HASHBYTES('SHA2_256', 
            CONCAT(
                CAST(NEWID() AS VARCHAR(36)), '|'
                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                ,CAST(NEWID() AS VARCHAR(36)), '|'
                -- Add row-specific data for extra uniqueness
                ,CAST(f.[Order No] AS VARCHAR(100))
            )
        ) AS BINARY(8)) AS BIGINT))  AS ID
	, '501' Cmpny  --Changed from 201 to 501 for D365
	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
	, 'Invoiced' AS [SalesLine_Status]
	, CONVERT(datetime2(6), COALESCE(f.[Invoice Date], f.[Order Date])) 	DATE
	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(f.[Invoice Date], f.[Order Date])),112))	DATEKey
	, CONVERT(datetime2(6), f.[Order Date] ) AS OrderDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	OrderDateKey
	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	, CONVERT(datetime2(6), f.[Invoice Date] ) AS ShipDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Invoice Date] ),112))	ShipDateKey

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(datetime2(6), f.[Invoice Date] ) AS InvoiceDate
--	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Invoice Date] ),112))	InvoiceDateDateKey
	, '501' as [Legal_Entity_ID]  --Changed from 201 to 501 for D365

	, 'A201'+Trim(f.[Customer No])+'000000'  CustomerID
	, null as [InvoiceAccount]
	, COALESCE(x.D365_ProductID, f.[Product Name])  ProductID
	----,[CPCID]  ----replaced with CASE logic code below
	,'501'
			+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 	CPCID
	----, 'A201'+Trim(f.[Customer No])+'000000'+'---'+Trim(f.[Product Name]) AS CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, [Invoice No]  InvoiceNo
	, [Order No]  Customer_Order_Number
	, [Net Weight LBS] as [Quantity]
	, 'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Net Weight LBS]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'USD' as [Currency]
	,CONVERT(decimal(38,6), [Net Amount]) AS [Amount]
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]
	,null as [Amount_Currency]
	,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [TotalCost]
	,CONVERT(varchar(50),'TEDA') AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
	,-1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	,ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	, CONVERT(datetime2(6), f.[Order Date] ) AS [SalesLineCreatedDate]
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	[SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]


	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ Trim(f.[Product Name])
		ELSE 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN f.[Product Name]   
			ELSE COALESCE(x.D365_ProductID, f.[Product Name])
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'USD' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, CONVERT(decimal(38,6), [Net Amount]) as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]
		
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,6), [Net Amount]) [InvoiceLineAmount]
--	, CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_USD]
--	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'USD' [InvoiceCurrency_Code]
--	,'LB' as [InvoiceSalesUnit]
--	,[Net Weight LBS] as [InvoiceQty]
--	,CONVERT(decimal(38,6), [Net Weight LBS]) as [InvoiceQuantity_LBs]
--	,CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [InvoiceQuantity_KGs]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0 as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, 0 as [InvoiceTxn_USD_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

from tbl_RESULTSSLSBYYR_TEDA f
left join [dbo].[XREF_Product_ID] X 
	ON f.[Product Name] = x.Apollo_ProductID  
	  AND '201' = X.Company
	  --AND '101' = case when X.Company='001' then '101' else X.Company end
	  
LEFT JOIN mtbl_EDW_DIM_Account dc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dc.Customer_ID
		AND '501' = dc.CMPNY  --Changed from 201 to 501 for D365
		AND CONVERT(datetime2(6), f.[Order Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dcc.Customer_ID
		AND '501' = dcc.CMPNY  --Changed from 201 to 501 for D365
		AND dcc.RecordStatus=1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Search_Name = dp2.Search_Name
			  AND p.CMPNY = dp2.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp2.Start_Date
			       OR (p.Start_Date = dp2.Start_Date AND p.ProductKey > dp2.ProductKey)))
		AND dp.ProductKey IS NULL

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
		AND dpc.Record_Status=1
		AND dpc.rn = 1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
--		AND dpc2.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Search_Name, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
		AND dpc2.Record_Status=1
		AND dpc2.rn = 1
		AND dpc.ProductKey IS NULL

-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = '501'
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(f.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON '501' = dle.CMPNY  --Changed from 201 to 501 for D365
		AND dle.RecordStatus=1


LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON '201' = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON 'A201'+Trim(f.[Customer No])+'000000' = lda.CustomerID
		AND '201' = lda.CMPNY  --Changed from 201 to 501 for D365 -- need to use the legacy company of 201
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number

--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1

--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON 'A201'+Trim(f.[Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND '501' = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND f.[Order Date] between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
	ON 'A201'+Trim(f.[Customer No])+'000000' = dmsc.CustomerID
		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dmsc.ProductID
		AND '501' = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[Invoice Date] ) 
			between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[Invoice Date] ) 
			between erTxnCNY.validfrom and erTxnCNY.validto

--left outer join vw360_Dim_Account on
--'A201'+tbl_RESULTSSLSBYYR_TEDA.[Customer No]+'000000'  = vw360_Dim_Account.CustomerID

--left outer join vw360_Dim_Product on
--tbl_RESULTSSLSBYYR_TEDA.[Product Name]= vw360_Dim_Product.Product_Code

--where 
--[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
--and isNull([Invoice No],'0')<>'0'
--and CAST([Invoice Date] as date)>= '01/01/2023'

where 
[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
and [Customer Name] not like '%SHAM%'
and isNull([Invoice No],'0')<>'0'
and CAST([Invoice Date] as date)>= '2026-01-01'



----------
union all
----------


---------------------------------------------------------------------------------
------ Section 3A: Open Orders BVBA  -------COMMENTED OUT 2026-09-30 IN PREPATION FOR GO LIVE IN D365
----------------------------------------------------------------------------------

----SELECT  ABS(CAST(CAST(
----        HASHBYTES('SHA2_256', 
----            CONCAT(
----                CAST(NEWID() AS VARCHAR(36)), '|'
----                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
----                ,CAST(NEWID() AS VARCHAR(36)), '|'
----                -- Add row-specific data for extra uniqueness
----                ,CAST(f.[Order No] AS VARCHAR(100))
----            )
----        ) AS BINARY(8)) AS BIGINT))  AS ID
----	, CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end Cmpny
----	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
----	, 'Open' AS [SalesLine_Status]
----	, CONVERT(datetime2(6), COALESCE(
----					case when CONVERT(datetime2(6), [Invoice Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
----					,case when CONVERT(datetime2(6), [Ship Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
----					, [Ord Date])) 	DATE
----	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(
----					case when CONVERT(datetime2(6), [Invoice Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
----					,case when CONVERT(datetime2(6), [Ship Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
----					, [Ord Date])),112))	DATEKey
----	, CONVERT(datetime2(6), [Ord Date] ) AS OrderDate
----	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	OrderDateKey
----	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
----	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
----	, case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end AS ShipDate
----	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end,112))	ShipDateKey

----	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
----	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

----	, case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end AS InvoiceDate
----	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end,112))	InvoiceDateDateKey
----	,CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end as [Legal_Entity_ID]

------	, 'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6) as CustomerID -- KY 4/8/26
----	, 'A' + f.Cmpny 
----       + TRIM(f.[Customer No])
----       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) as CustomerID
----	, null as [InvoiceAccount]
----	, COALESCE(x.D365_ProductID, f.Product)  ProductID
----	----,[CPCID]  ----replaced with CASE logic code below
----	,CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end
----			+'-'+ COALESCE(Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
----			+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 	CPCID
----	--, 'A'+Trim(f.Cmpny)+Trim([Customer No])+Trim([Ship To No])+'---'+Trim(Product) AS CPCID
----	, [Invoice No]  InvoiceNo
----	, [Order No]  Customer_Order_Number
----	, [Lbs Ordered] as [Quantity]
----	, 'LB' as [Quantity_UoM]
----	,CONVERT(decimal(38,6), [Lbs Ordered]) as [Quantity_LBs]
----	,CONVERT(decimal(38,6), [Lbs Ordered]) * 0.45359237 as [Quantity_KGs]
----	,null AS [Volume]
----	,null as [Volume_UoM]
----	,null as [Price]
----	,'EUR' as [Currency]
----	,CONVERT(decimal(38,2), Extension) /* * ddf.Rate*/  as Amount  --Cmmented the * ddf.Rate so this value is reported in original EUR currency per Kevin Y. 2026-07-22 
----	--,CONVERT(decimal(38,2), Extension) * 1.171570000 as Amount
----	,'01/01/1900' AS [InvoiceDate]
----	,19000101 as [InvoiceDateKey]
----	,null as [Amount_Currency]
----	,null as [remainsalesfinancial]
----	,null as [remainsalesphysical]
----	,null as [Remain_Sales_Financial_Quantity_LBs]
----	,null as [Remain_Sales_Financial_Quantity_KGs]
----	,null as [Remain_Sales_Physical_Quantity_LBs]
----	,null as [Remain_Sales_Physical_Quantity_KGs]
----	,null as [Returned_Quantity]
 ----   ,null as [Returned_Quantity_LBS]
----	,null as [Returned_Quantity_KGS]
----	,null as [Returned_Amount]
----	,null as [SalesLine_Salesman_ID]
----	,null as [Customer_Salesman_ID]
----	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
----	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
----	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
----	--,CONVERT(decimal(38,4), 0) as [TotalCost]
----	,CONVERT(varchar(50),'BRILJANT') AS [Source]
----	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
----	, ISNULL(dcc.CustomerKey, -1) CustomerKey
----	, -1 HistoricInvoiceCustomerKey
----	, -1 InvoiceCustomerKey
----	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
----	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
----	,-1 as [StandardCostKey]
----	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
----	,-1 as [SiteKey]
----	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
----	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
----	, COALESCE(de3.EmployeeKey, de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
----	, -1 as [SalesTaker_EmployeeKey]
----	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
----	,-1 as [SalesOrderKey]
----	,null as [OnHold]
----	,null as [OrderOnHold]
----	,null as [HoldCode]
----	,null as [HoldReasonCode]
----	,null as [SalesOrderLineNumber]
----	, CONVERT(datetime2(6), [Ord Date] ) AS [SalesLineCreatedDate]
----	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	[SalesLineCreatedDateKey]
----	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
----	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
----	,NULL [PurchaseOrderFormNumber]
----	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

----	,case when isnull(dpc.isphantom,'') = 'Yes' 
----		THEN 
----			CASE WHEN f.Cmpny in ('001','002') then '101' 
----				 WHEN f.Cmpny = '101' THEN '301'  
----				 WHEN f.Cmpny = '201' THEN '501'
----				 WHEN f.CMPNY = '999' THEN '301'
----				 else f.Cmpny end
----					+'-'+ COALESCE(Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
----					+'-'+ Trim(f.Product) 
----		ELSE 
----			CASE WHEN f.Cmpny in ('001','002') then '101' 
----				 WHEN f.Cmpny = '101' THEN '301'  
----				 WHEN f.Cmpny = '201' THEN '501'
----				 WHEN f.CMPNY = '999' THEN '301'
----				 else f.Cmpny end
----					+'-'+ COALESCE(Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
----					+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 
----		END CPCID2
----		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
----			THEN f.Product   
----			ELSE COALESCE(x.D365_ProductID, f.Product)
----			END) as ProductID2
----	, dpc.IsPhantom  IsPhantom2


----	-- === ADDED: multi-currency conversion columns  ===
----	-- Audit: FROM-currency for each conversion basis
----	, 'EUR' [Txn_Source_Currency]
----	, NULL as [Cost_Source_Currency]
----	-- Txn basis: Price (base f.[Price])
----	, null as [SalesPrice_USD]
----	, null as [SalesPrice_EUR]
----	, null as [SalesPrice_CNY]
----	-- Txn basis: Amount (base null as [Amount])
----	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension) as [Amount_USD]
----	, CONVERT(decimal(38,2), Extension) as [Amount_EUR]
----	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension) as [Amount_CNY]
----	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
----	, null as [Returned_Amount_USD]
----	, null as [Returned_Amount_EUR]
----	, null as [Returned_Amount_CNY]
----	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
----	--, null as [Total_Direct_Cost_Standard_USD]
----	--, null as [Total_Direct_Cost_Standard_EUR]
----	--, null as [Total_Direct_Cost_Standard_CNY]
----	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
----	--, null as [Total_Overhead_Cost_Standard_USD]
----	--, null as [Total_Overhead_Cost_Standard_EUR]
----	--, null as [Total_Overhead_Cost_Standard_CNY]
----	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
----	--, null as [Packaging_Cost_Standard_USD]
----	--, null as [Packaging_Cost_Standard_EUR]
----	--, null as [Packaging_Cost_Standard_CNY]
----	---- Cost/MST basis: TotalCost (base null as [TotalCost])
----	--, null as [TotalCost_USD]
----	--, null as [TotalCost_EUR]
----	--, null as [TotalCost_CNY]
		
----	, CONVERT(decimal(38,2), Extension) [InvoiceLineAmount]
----	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_USD]
----	, CONVERT(decimal(38,2), Extension)                           as [InvoiceLineAmount_EUR]
----	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_CNY]
----	, NULL [InvoiceLineAmountMST]
----	, 'EUR' [InvoiceCurrency_Code]
----	,'LB' as [InvoiceSalesUnit]
----	,[Lbs Ordered] as [InvoiceQty]
----	,CONVERT(decimal(38,6), [Lbs Ordered]) as [InvoiceQuantity_LBs]
----	,CONVERT(decimal(38,6), [Lbs Ordered]) * 0.45359237 as [InvoiceQuantity_KGs]

----	-- Rate-missing flags (1 = real conversion needed but no rate row found)
----	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_USD_Rate_Missing]
----	, 0 as [Txn_EUR_Rate_Missing]
----	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
----	, null as [Cost_USD_Rate_Missing]
----	, null as [Cost_EUR_Rate_Missing]
----	, null as [Cost_CNY_Rate_Missing]
	
----	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_USD_Rate_Missing]
----	, 0 as [InvoiceTxn_EUR_Rate_Missing]
----	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

----from tbl_RESULTSSLSBYYR_BVBA_Open f

----left join mtbl_EDW_Dim_Date_Forex ddf on f.[Ord Date] = ddf.date 

---- left join [dbo].[XREF_Product_ID] X 
----	ON f.Product = x.Apollo_ProductID  
----	--  AND case when f.Cmpny='201' then '101' else f.Cmpny end = X.Company
	  
----LEFT JOIN mtbl_EDW_DIM_Account dc
----	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
------	ON f.[Customer No]  = dc.Customer_ID
------	ON 'A'+f.Cmpny+trim([Customer No])+'000000'  = dc.Customer_ID
----		--'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6)  = dc.Customer_ID
----	ON 'A' + f.Cmpny 
----       + TRIM(f.[Customer No])
----       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dc.Customer_ID
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dc.CMPNY
----		AND CONVERT(datetime2(6), [Ord Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

----LEFT JOIN mtbl_EDW_DIM_Account dcc
----	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
------	ON f.[Customer No]  = dc.Customer_ID
------	ON 'A'+f.Cmpny+trim([Customer No])+'000000'  = dcc.Customer_ID
----		--'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6)  = dcc.Customer_ID
----	ON 'A' + f.Cmpny 
----       + TRIM(f.[Customer No])
----       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dcc.Customer_ID
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dcc.CMPNY
----		AND dcc.RecordStatus=1

----LEFT JOIN mtbl_EDW_DIM_Product dp
----	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
----	ON COALESCE(x.D365_ProductID, f.Product) = dp.Product_ID
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dp.CMPNY
----		AND CONVERT(datetime2(6), [Ord Date] ) between dp.Start_Date and dp.End_Date

----LEFT JOIN mtbl_EDW_DIM_Product dp2
----	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
----	ON COALESCE(x.D365_ProductID, f.Product) = dp2.Search_Name
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dp2.CMPNY
----		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp2.Start_Date and dp2.End_Date

----LEFT JOIN mtbl_EDW_DIM_Product dpc
----	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
----	ON COALESCE(x.D365_ProductID, f.Product) = dpc.Product_ID
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dpc.CMPNY
----		AND dpc.Record_Status=1

----LEFT JOIN mtbl_EDW_DIM_Product dpc2
----	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
----	ON COALESCE(x.D365_ProductID, f.Product) = dpc2.Search_Name
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dpc2.CMPNY
----		AND dpc2.Record_Status=1

----LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
----	ON CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dle.CMPNY
----		AND dle.RecordStatus=1


----LEFT JOIN mtbl_EDW_DIM_Warehouse dw
----	ON CASE 
----				WHEN f.Warehouse IN ('','n.a.','Not Applicable','Not Available') THEN 'UNKNOWN'
----				WHEN f.Cmpny in ('001','002') then '101' 
----				WHEN f.Cmpny = '101' THEN '301'  
----				WHEN f.Cmpny = '201' THEN '501'
----				WHEN f.CMPNY = '999' THEN '301'
----				ELSE f.Cmpny 
----			END  = dw.CMPNY
----		AND CASE 
----				WHEN f.Warehouse IN ('','n.a.') THEN 'not applicable'
----				ELSE f.Warehouse
----			END = dw.Warehouse_ID

----LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
----	--ON f.[Customer No] = lda.CustomerID
----	ON 'A' + f.Cmpny 
----       + TRIM(f.[Customer No])
----       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = lda.CustomerID
----		AND f.Cmpny = lda.CMPNY
----		AND lda.RecordStatus=1

----LEFT JOIN mtbl_EDW_DIM_Employee de
----	ON lda.Salesman = de.Employee_Name

------LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
------	ON xrs.Apollo_SalesmanName = lda.Salesman

------LEFT JOIN mtbl_EDW_DIM_Employee de2
------	ON xrs.D365_SalesmanID = de2.Personnel_Number

----LEFT JOIN mtbl_EDW_DIM_Employee de2
----	--ON xrs.D365_SalesmanID = de2.Personnel_Number
----	ON dcc.Salesman_ID = de2.Personnel_Number
----	  AND de2.RecordStatus = 1

----LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
----	ON xrs.Apollo_SalesmanName = lda.Salesman

----LEFT JOIN mtbl_EDW_DIM_Employee de3
----	ON xrs.D365_SalesmanID = de3.Personnel_Number

------LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
------	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
------		AND COALESCE(x.D365_ProductID, f.Product) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
------		AND CASE WHEN f.Cmpny in ('001','002') then '101'   --Per Kevin Y 2026-02-02 historic value not needed
------		 WHEN f.Cmpny = '101' THEN '301'    --Per Kevin Y 2026-02-02 historic value not needed
------		 WHEN f.Cmpny = '201' THEN '501'  --Per Kevin Y 2026-02-02 historic value not needed
------		 WHEN f.CMPNY = '999' THEN '301'  --Per Kevin Y 2026-02-02 historic value not needed
------		 else f.Cmpny end = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
------		AND CONVERT(datetime2(6), [Ord Date] ) between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

----LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
----	ON 'A' + f.Cmpny 
----       + TRIM(f.[Customer No])
----       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dmsc.CustomerID
----		AND COALESCE(x.D365_ProductID, f.Product) = dmsc.ProductID
----		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
----		 WHEN f.Cmpny = '101' THEN '301'  
----		 WHEN f.Cmpny = '201' THEN '501'
----		 WHEN f.CMPNY = '999' THEN '301'
----		 else f.Cmpny end = dmsc.CMPNY
----		AND dmsc.RecordStatus=1

----LEFT JOIN (SELECT street
----			, city
----			, state
----			, zipcode
----			, country
----			, min(AddressKey) AddressKey
----			FROM mtbl_EDW_DIM_Address
----			WHERE RecordStatus = 1
----			GROUP BY street
----			, city
----			, state
----			, zipcode
----			, country) da
----	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
----      AND isnull(lda.[City],'')    = da.City
----      AND isnull(lda.[State],'')   = da.State
----      AND isnull(lda.[ZIP],'')     = da.ZipCode
----      AND isnull(lda.[Country],'') = da.Country


----LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnUSD
----	ON erTxnUSD.fromcurrencycode = 'EUR'
----		AND erTxnUSD.tocurrencycode   = 'USD'
----		AND erTxnUSD.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
----		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end 
----			between erTxnUSD.validfrom and erTxnUSD.validto

----LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
----	ON erTxnCNY.fromcurrencycode = 'EUR'
----		AND erTxnCNY.tocurrencycode   = 'CNY'
----		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
----		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end
----			between erTxnCNY.validfrom and erTxnCNY.validto

------left outer join vw360_Dim_Account on
------'A'+tbl_RESULTSSLSBYYR_BVBA_Open.Cmpny+tbl_RESULTSSLSBYYR_BVBA_Open.[Customer No]+tbl_RESULTSSLSBYYR_BVBA_Open.[Ship To No]  = vw360_Dim_Account.CustomerID

------left outer join vw360_Dim_Product on
------tbl_RESULTSSLSBYYR_BVBA_Open.Product= vw360_Dim_Product.Product_Code

----where 
----[Customer No] not like ('%SHAM%') --AND Cast([Invoice Date] AS DATE) >= '2026-01-01'


-----------------
----union all
-----------------

-----------------------------------------------------------------------------
-- Section 3B: Current Year - TEDA [Open Order]
-----------------------------------------------------------------------------

SELECT  ABS(CAST(CAST(
        HASHBYTES('SHA2_256', 
            CONCAT(
                CAST(NEWID() AS VARCHAR(36)), '|'
                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                ,CAST(NEWID() AS VARCHAR(36)), '|'
                -- Add row-specific data for extra uniqueness
                ,CAST(f.[Order No] AS VARCHAR(100))
            )
        ) AS BINARY(8)) AS BIGINT))  AS ID
	, '501' Cmpny  --Changed from 201 to 501 for D365
	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
	, 'Open' AS [SalesLine_Status]
	, CONVERT(datetime2(6), COALESCE(f.[expected Ship Date], f.[Order Date])) 	DATE
	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(f.[expected Ship Date], f.[Order Date])),112))	DATEKey
	, CONVERT(datetime2(6), f.[Order Date] ) AS OrderDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	OrderDateKey
	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	, CONVERT(datetime2(6), f.[expected Ship Date] ) AS ShipDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[expected Ship Date] ),112))	ShipDateKey

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(datetime2(6), f.[expected Ship Date] ) AS InvoiceDate
--	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[expected Ship Date] ),112))	InvoiceDateDateKey
	, '501' as [Legal_Entity_ID]  --Changed from 201 to 501 for D365

	, 'A201'+Trim(f.[Customer No])+'000000' CustomerID
	, null as [InvoiceAccount]
	, COALESCE(x.D365_ProductID, f.[Product Name])  ProductID
	----,[CPCID]  ----replaced with CASE logic code below
	,'501'
			+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 	CPCID
	--, 'A201'+Trim([Customer No])+'000000'+'---'+Trim([Product Name]) AS CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, [Invoice No]  InvoiceNo
	, [Order No]  Customer_Order_Number
	, [Net Weight LBS] as [Quantity]
	, 'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Net Weight LBS]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'USD' as [Currency]
	,CONVERT(decimal(38,6), [Net Amount]) AS [Amount]
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]
	,null as [Amount_Currency]
    ,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [TotalCost]
	,CONVERT(varchar(50),'TEDA') AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
	,-1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	,ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	, CONVERT(datetime2(6), f.[Order Date] ) AS [SalesLineCreatedDate]
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	[SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ Trim(f.[Product Name])
		ELSE 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN f.[Product Name]   
			ELSE COALESCE(x.D365_ProductID, f.[Product Name])
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'USD' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, CONVERT(decimal(38,6), [Net Amount]) as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,6), [Net Amount]) [InvoiceLineAmount]
--	, CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_USD]
--	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'USD' [InvoiceCurrency_Code]
--	,'LB' as [InvoiceSalesUnit]
--	,[Net Weight LBS] as [InvoiceQty]
--	,CONVERT(decimal(38,6), [Net Weight LBS]) as [InvoiceQuantity_LBs]
--	,CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [InvoiceQuantity_KGs]

	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0 as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, 0 as [InvoiceTxn_USD_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

from tbl_RESULTSSLSBYYR_TEDA f
left join [dbo].[XREF_Product_ID] X 
	ON f.[Product Name] = x.Apollo_ProductID  
	  AND '201' = X.Company
--	  AND '101' = case when X.Company='001' then '101' else X.Company end
	  
LEFT JOIN mtbl_EDW_DIM_Account dc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dc.Customer_ID
		AND '501' = dc.CMPNY  --Changed from 201 to 501 for D365
		AND CONVERT(datetime2(6), f.[Order Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dcc.Customer_ID
		AND '501' = dcc.CMPNY  --Changed from 201 to 501 for D365
		AND dcc.RecordStatus=1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Search_Name = dp2.Search_Name
			  AND p.CMPNY = dp2.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp2.Start_Date
			       OR (p.Start_Date = dp2.Start_Date AND p.ProductKey > dp2.ProductKey)))
		AND dp.ProductKey IS NULL

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
		AND dpc.Record_Status=1
		AND dpc.rn = 1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
--		AND dpc2.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Search_Name, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
		AND dpc2.Record_Status=1
		AND dpc2.rn = 1
		AND dpc.ProductKey IS NULL

-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = '501'
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(f.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON '501' = dle.CMPNY  --Changed from 201 to 501 for D365
		AND dle.RecordStatus=1


LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON '201' = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON 'A201'+Trim(f.[Customer No])+'000000' = lda.CustomerID
		AND '201' = lda.CMPNY  --Changed from 201 to 501 for D365 -- need to use the legacy company of 201
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number

--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1

--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON 'A201'+Trim(f.[Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND '501' = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
	ON 'A201'+Trim(f.[Customer No])+'000000' = dmsc.CustomerID
		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dmsc.ProductID
		AND '501' = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[expected Ship Date] )
			between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[expected Ship Date] )
			between erTxnCNY.validfrom and erTxnCNY.validto

--left outer join vw360_Dim_Account on
--'A201'+tbl_RESULTSSLSBYYR_TEDA.[Customer No]+'000000'  = vw360_Dim_Account.CustomerID

--left outer join vw360_Dim_Product on
--tbl_RESULTSSLSBYYR_TEDA.[Product Name]= vw360_Dim_Product.Product_Code

where 
[Customer No] not in ('C1E101','C1E201')
and [Customer Name] not like '%SHAM%'
and isNull([Invoice No],'Open Order')='Open Order'

UNION ALL
-------------------------------------------------------------------------------------------
--  Section 4A
-- Reconciliation Amount per Mohamed
-------------------------------------------------------------------------------------------

     SELECT Top 1 ABS(CAST(CAST(
                HASHBYTES('SHA2_256', 
                    CONCAT(
                        CAST(NEWID() AS VARCHAR(36)), '|'
                        ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                        ,CAST(NEWID() AS VARCHAR(36)), '|'
                        -- Add row-specific data for extra uniqueness
                        ,CAST(s.CMPNY AS VARCHAR(100))
                    )
                ) AS BINARY(8)) AS BIGINT))  AS ID
	,CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end AS CMPNY
	,'Invoiced' as [SalesLine_Status]
	,d.Date as 	DATE
	,d.DateKey	DATEKey
	,'01/01/1900' as [OrderDate]
	,19000101 as [OrderDateKey]
	,'01/01/1900' as [SalesLine_RequestedShipDate]
	,19000101 as [SalesLine_RequestedShipDateKey]
	,'01/01/1900' as [SalesLine_ShipDate]
	,19000101 as [SalesLine_ShipDateKey]
	,'01/01/1900' as [SalesLine_DeliveryDate]
	,19000101 as [SalesLine_DeliveryDateKey]
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
	,CASE WHEN s.Cmpny='001' then '101' else s.Cmpny end as [Legal_Entity_ID]
	,null as CustomerID
	,s.[Reconciliation_Year]  as [InvoiceAccount]
	,null as [ProductID]
	,CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end
			+'-'+  'ADJUSTMENT' as CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	,null as [InvoiceNo]
	,null as [Customer_Order_Number]
	,0 as [Quantity]
	,null as [Quantity_UoM]
	,0 as [Quantity_LBs]
	,0 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'USD' as [Currency]
	,s.[Total_Adjustments] AS [Amount]
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]
	,null as [Amount_Currency]
	,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	,'ADJUSTMENTS' AS [Source]
	, -1 as HistoricCustomerKey
	, -1 as CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, -1 as HistoricProductKey
	, -1 as ProductKey
	, -1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) as  Legal_EntityKey
	, -1 as [SiteKey]
	, -1 as  [SalesLine_EmployeeKey]
	, -1 as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, -1 as WarehouseKey
	, -1 as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	,'01/01/1900' as [SalesLineCreatedDate]
	,19000101 as [SalesLineCreatedDateKey]
	, -1 as MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	, -1 [DeliveryAddressKey]


	,NULL CPCID2
	,NULL ProductID2
	,NULL  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'USD' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, s.[Total_Adjustments] as [Amount_USD]
	, erTxnEUR.ExchangeRate * s.[Total_Adjustments] as [Amount_EUR]
	, erTxnCNY.ExchangeRate * s.[Total_Adjustments] as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,6), s.[Total_Adjustments]) [InvoiceLineAmount]
--	, CONVERT(decimal(38,6), s.[Total_Adjustments]) as [InvoiceLineAmount_USD]
--	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), s.[Total_Adjustments]) as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), s.[Total_Adjustments]) as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'USD' [InvoiceCurrency_Code]
--	,NULL as [InvoiceSalesUnit]
--	,0 as [InvoiceQty]
--	,0 [InvoiceQuantity_LBs]
--	,0 [InvoiceQuantity_KGs]



	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0 as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, 0 as [InvoiceTxn_USD_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

FROM [dbo].[tbl_Reconciliation_Adjustments] s
left outer join (select [Reconciliation Year], min(date) Date, min(datekey) DateKey FROM [dbo].[tbl_Dim_Date] group by [Reconciliation Year]) d on
d.[Reconciliation Year] = s.[Reconciliation_Year]

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON CASE WHEN s.Cmpny in ('001','002') then '101' 
		 WHEN s.Cmpny = '101' THEN '301'  
		 WHEN s.Cmpny = '201' THEN '501'
		 WHEN s.CMPNY = '999' THEN '301'
		 else s.Cmpny end = dle.CMPNY  --Changed from 201 to 501 for D365
		AND dle.RecordStatus=1


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND '01/01/1900'
			between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND '01/01/1900'
			between erTxnCNY.validfrom and erTxnCNY.validto


----------
union all
----------


-----------------------------------------------------------------------------------
---  Begin STATIC TABLES    Data Through  12/31/2025
---  BVBA   and   TEDA
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------
-- Section S1: Thru_2025 - BVBA [Closed Order]
-----------------------------------------------------------------------------

SELECT  ABS(CAST(CAST(
        HASHBYTES('SHA2_256', 
            CONCAT(
                CAST(NEWID() AS VARCHAR(36)), '|'
                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                ,CAST(NEWID() AS VARCHAR(36)), '|'
                -- Add row-specific data for extra uniqueness
                ,CAST(f.[Order No] AS VARCHAR(100))
            )
        ) AS BINARY(8)) AS BIGINT))  AS ID
	, CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end  Cmpny
	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
	, 'Invoiced' AS [SalesLine_Status]
	, CONVERT(datetime2(6), COALESCE(
					case when CONVERT(datetime2(6), [Invoice Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
					,case when CONVERT(datetime2(6), [Ship Date] )<='01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
					, [Ord Date])) 	DATE
	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(
					case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then NULL else CONVERT(datetime2(6), [Invoice Date] ) end
					,case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then NULL else CONVERT(datetime2(6), [Ship Date] ) end 
					, [Ord Date])),112))	DATEKey
	, CONVERT(datetime2(6), [Ord Date] ) AS OrderDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	OrderDateKey
	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	, case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end AS ShipDate
	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Ship Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Ship Date] ) end,112))	ShipDateKey

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end AS InvoiceDate
--	, convert(int, convert(char(8), case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end,112))	InvoiceDateDateKey

	

	,CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end as [Legal_Entity_ID]
--	, 'A'+f.Cmpny+trim([Customer No])+'000000' as CustomerID

--	, 'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6) as CustomerID - KY 4/8/26
	, COALESCE(y.D365_CustomerID, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6)) as CustomerID
	
	, null as [InvoiceAccount]
	, COALESCE(x.D365_ProductID, f.Product)  ProductID
	----,[CPCID]  ----replaced with CASE logic code below
	,CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end
			+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 	CPCID
	--, 'A' + Trim(f.Cmpny) + Trim([Customer No]) + Trim([Ship To No]) + '---' + Trim(f.Product) AS CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, [Invoice No]  InvoiceNo
	, [Order No]  Customer_Order_Number
	, [Lbs Shipped] as [Quantity]
	, 'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Lbs Shipped]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Lbs Shipped]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'EUR' as [Currency]
	,CONVERT(decimal(38,2), Extension) /* * ddf.Rate*/ as Amount  --Commented the * ddf.Rate so this value is reported in original EUR currency per Kevin Y. 2026-07-22 
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]	
	,null as [Amount_Currency]
    ,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [TotalCost]
	,CONVERT(varchar(50),'BRILJANT') AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
	,-1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	,ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	, CONVERT(datetime2(6), [Ord Date] ) AS [SalesLineCreatedDate]
	, convert(int, convert(char(8), CONVERT(datetime2(6), [Ord Date] ),112))	[SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
			CASE WHEN f.Cmpny in ('001','002') then '101' 
				 WHEN f.Cmpny = '101' THEN '301'  
				 WHEN f.Cmpny = '201' THEN '501'
				 WHEN f.CMPNY = '999' THEN '301'
				 else f.Cmpny end
					+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
					+'-'+ Trim(f.Product) 
		ELSE 
			CASE WHEN f.Cmpny in ('001','002') then '101' 
				 WHEN f.Cmpny = '101' THEN '301'  
				 WHEN f.Cmpny = '201' THEN '501'
				 WHEN f.CMPNY = '999' THEN '301'
				 else f.Cmpny end
					+'-'+ COALESCE(y.D365_CustomerID, Trim(f.[Customer No]) + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6), 'UnknownCustomer')
					+'-'+ COALESCE(x.D365_ProductID, Trim(f.Product), 'UnknownProduct') 
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN f.Product   
			ELSE COALESCE(x.D365_ProductID, f.Product)
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'EUR' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension) as [Amount_USD]
	, CONVERT(decimal(38,2), Extension) as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension) as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]
		
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,2), Extension) [InvoiceLineAmount]
--	, erTxnUSD.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_USD]
--	, CONVERT(decimal(38,2), Extension)                           as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,2), Extension)   as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'EUR' [InvoiceCurrency_Code]
--	, 'LB' as [InvoiceSalesUnit]
--	, [Lbs Shipped] as [InvoiceQty]
--	, CONVERT(decimal(38,6), [Lbs Shipped]) as [InvoiceQuantity_LBs]
--	, CONVERT(decimal(38,6), [Lbs Shipped]) * 0.45359237 as [InvoiceQuantity_KGs]


	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_USD_Rate_Missing]
	, 0 as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CASE WHEN erTxnUSD.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_USD_Rate_Missing]
--	, 0 as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

FROM tbl_RESULTSSLSBYYR_BVBA_Thru2025 f

left join mtbl_EDW_Dim_Date_Forex ddf on f.[Invoice Date] = ddf.date 

 left join [dbo].[XREF_Product_ID] X 
	ON f.Product = x.Apollo_ProductID  
	  AND f.Cmpny = X.Company
	  

 left join [dbo].[XREF_Customer_ID] y 
	----ON f.[Customer No] = y.Apollo_CustomerID 
	ON 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = y.Apollo_CustomerID
	  AND f.Cmpny = y.Company

	  
LEFT JOIN mtbl_EDW_DIM_Account dc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
--	ON f.[Customer No]  = dc.Customer_ID
--	ON 'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No]  as varchar(6)),6) = dc.Customer_ID -- KY 4/8/26
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dc.Customer_ID -- KY 6/15/26
--	ON 'A' + f.Cmpny 
--       + TRIM(f.[Customer No])
--       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dc.Customer_ID
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dc.Customer_ID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dc.CMPNY
		AND CONVERT(datetime2(6), [Ord Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
--	ON f.[Customer No]  = dc.Customer_ID
--	ON'A'+f.Cmpny+trim([Customer No])+RIGHT('000000'+CAST([Ship To No] as varchar(6)),6) = dcc.Customer_ID -- KY 4/8/26
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dcc.Customer_ID -- KY 6/15/26
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dcc.Customer_ID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dcc.CMPNY
		AND dcc.RecordStatus=1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
--	ON COALESCE(x.D365_ProductID, f.Product) = dp.Product_ID
		----AND f.Cmpny = dp.CMPNY
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dp.CMPNY
--		AND CONVERT(datetime2(6), [Ord Date] ) between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
	ON COALESCE(x.D365_ProductID, f.Product) = dp.Product_ID
		----AND f.Cmpny = dp.CMPNY
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dp.CMPNY
		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND CONVERT(datetime2(6), f.[Ord Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp2
	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
--	ON COALESCE(x.D365_ProductID, f.Product) = dp2.Search_Name
----		AND f.Cmpny = dp2.CMPNY
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dp2.CMPNY
--		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp2.Start_Date and dp2.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp2
	--ON coalesce(x.D365_ProductID, s.Product) = dp.Product_ID
	ON COALESCE(x.D365_ProductID, f.Product) = dp2.Search_Name
----		AND f.Cmpny = dp2.CMPNY
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dp2.CMPNY
		AND CONVERT(datetime2(6), f.[Ord Date] ) between dp2.Start_Date and dp2.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Search_Name = dp2.Search_Name
			  AND p.CMPNY = dp2.CMPNY
			  AND CONVERT(datetime2(6), f.[Ord Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp2.Start_Date
			       OR (p.Start_Date = dp2.Start_Date AND p.ProductKey > dp2.ProductKey)))
		AND dp.ProductKey IS NULL

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
--	ON COALESCE(x.D365_ProductID, f.Product) = dpc.Product_ID
----		AND f.Cmpny = dpc.CMPNY
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dpc.CMPNY
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
	ON COALESCE(x.D365_ProductID, f.Product) = dpc.Product_ID
----		AND f.Cmpny = dpc.CMPNY
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dpc.CMPNY
		AND dpc.Record_Status=1
		AND dpc.rn = 1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc2
	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
--	ON COALESCE(x.D365_ProductID, f.Product) = dpc2.Search_Name
		----AND f.Cmpny = dpc2.CMPNY
--		AND COALESCE(X.To_Company_D365, 
--		 CASE WHEN f.Cmpny in ('001','002') then '101' 
--		 WHEN f.Cmpny = '101' THEN '301'  
--		 WHEN f.Cmpny = '201' THEN '501'
--		 WHEN f.CMPNY = '999' THEN '301'
--		 else f.Cmpny end) = dpc2.CMPNY
--		AND dpc2.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Search_Name, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc2
	--ON coalesce(x.D365_ProductID, s.Product) = dpc.Product_ID
	ON COALESCE(x.D365_ProductID, f.Product) = dpc2.Search_Name
		----AND f.Cmpny = dpc2.CMPNY
		AND COALESCE(X.To_Company_D365, 
		 CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end) = dpc2.CMPNY
		AND dpc2.Record_Status=1
		AND dpc2.rn = 1
		AND dpc.ProductKey IS NULL

-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = CASE WHEN f.Cmpny in ('001','002') then '101' WHEN f.Cmpny = '101' THEN '301' WHEN f.Cmpny = '201' THEN '501' WHEN f.CMPNY = '999' THEN '301' else f.Cmpny end
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(f.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dle.CMPNY
		AND dle.RecordStatus=1


LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON CASE 
				WHEN f.Warehouse IN ('','n.a.','Not Applicable','Not Available') THEN 'UNKNOWN'
				WHEN f.Cmpny in ('001','002') then '101' 
				WHEN f.Cmpny = '101' THEN '301'  
				WHEN f.Cmpny = '201' THEN '501'
				WHEN f.CMPNY = '999' THEN '301'
				ELSE f.Cmpny 
			END  = dw.CMPNY
		AND CASE 
				WHEN f.Warehouse IN ('','n.a.') THEN 'not applicable'
				ELSE f.Warehouse
			END = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = lda.CustomerID
		AND f.Cmpny = lda.CMPNY
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number

--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1

--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON 'A'+f.Cmpny+trim([Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND COALESCE(x.D365_ProductID, f.Product) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CASE WHEN f.Cmpny in ('001','002') then '101'   --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.Cmpny = '101' THEN '301'    --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.Cmpny = '201' THEN '501'  --Per Kevin Y 2026-02-02 historic value not needed
--		 WHEN f.CMPNY = '999' THEN '301'  --Per Kevin Y 2026-02-02 historic value not needed
--		 else f.Cmpny end = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND CONVERT(datetime2(6), [Ord Date] ) between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
--	ON 'A' + f.Cmpny 
--       + TRIM(f.[Customer No])
--       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) = dmsc.CustomerID
	ON coalesce(y.D365_CustomerID
		, 'A' + f.Cmpny 
       + TRIM(f.[Customer No])
       + RIGHT('000000' + TRIM(CAST(f.[Ship to No] AS varchar(20))), 6) ) = dmsc.CustomerID
		AND COALESCE(x.D365_ProductID, f.Product) = dmsc.ProductID
		AND CASE WHEN f.Cmpny in ('001','002') then '101' 
		 WHEN f.Cmpny = '101' THEN '301'  
		 WHEN f.Cmpny = '201' THEN '501'
		 WHEN f.CMPNY = '999' THEN '301'
		 else f.Cmpny end = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnUSD
	ON erTxnUSD.fromcurrencycode = 'EUR'
		AND erTxnUSD.tocurrencycode   = 'USD'
		AND erTxnUSD.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end 
			between erTxnUSD.validfrom and erTxnUSD.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'EUR'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND case when CONVERT(datetime2(6), [Invoice Date] )<'01/01/1900' then '01/01/1900' else CONVERT(datetime2(6), [Invoice Date] ) end 
			between erTxnCNY.validfrom and erTxnCNY.validto


--LEFT OUTER JOIN vw360_Dim_Account
--	ON 'A' + f.Cmpny + f.[Customer No] + f.[Ship To No] = vw360_Dim_Account.CustomerID
--LEFT OUTER JOIN vw360_Dim_Product
--	ON f.Product = vw360_Dim_Product.Product_Code

WHERE [Customer No] NOT LIKE 'SHAM%'
AND Cast([Invoice Date] AS DATE) >= '2022-01-31' 
----------
union all
----------

-----------------------------------------------------------------------------
-- Section S2: Thru_2025 - TEDA [Closed Order]
-----------------------------------------------------------------------------

SELECT  ABS(CAST(CAST(
        HASHBYTES('SHA2_256', 
            CONCAT(
                CAST(NEWID() AS VARCHAR(36)), '|'
                ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
                ,CAST(NEWID() AS VARCHAR(36)), '|'
                -- Add row-specific data for extra uniqueness
                ,CAST(f.[Order No] AS VARCHAR(100))
            )
        ) AS BINARY(8)) AS BIGINT))  AS ID
	, '501' Cmpny  --Changed from 201 to 501 for D365
	--, CASE WHEN f.RecordType = 'Open Order' then 'Open' WHEN f.RecordType = 'Closed Order' then 'Invoiced' else f.RecordType end as [SalesLine_Status]
	, 'Invoiced' AS [SalesLine_Status]
	, CONVERT(datetime2(6), COALESCE(f.[Invoice Date], f.[Order Date])) 	DATE
	, convert(int, convert(char(8), CONVERT(datetime2(6), COALESCE(f.[Invoice Date], f.[Order Date])),112))	DATEKey
	, CONVERT(datetime2(6), f.[Order Date] ) AS OrderDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	OrderDateKey
	, CONVERT(datetime2(6), '01/01/1900') as [SalesLine_RequestedShipDate]
	, convert(int, 19000101) as [SalesLine_RequestedShipDateKey]
	, CONVERT(datetime2(6), f.[Invoice Date] ) AS ShipDate
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Invoice Date] ),112))	ShipDateKey

	,CONVERT(datetime2(6), '01/01/1900') as [SalesLine_DeliveryDate]
	,convert(int, 19000101) as [SalesLine_DeliveryDateKey]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(datetime2(6), f.[Invoice Date] ) AS InvoiceDate
--	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Invoice Date] ),112))	InvoiceDateDateKey
	, '501' as [Legal_Entity_ID]  --Changed from 201 to 501 for D365

	, 'A201'+Trim(f.[Customer No])+'000000'  CustomerID
	, null as [InvoiceAccount]
	, COALESCE(x.D365_ProductID, f.[Product Name])  ProductID
	----,[CPCID]  ----replaced with CASE logic code below
	,'501'
			+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
			+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 	CPCID
	--, 'A201'+Trim(f.[Customer No])+'000000'+'---'+Trim(f.[Product Name]) AS CPCID
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, [Invoice No]  InvoiceNo
	, [Order No]  Customer_Order_Number
	, [Net Weight LBS] as [Quantity]
	, 'LB' as [Quantity_UoM]
	,CONVERT(decimal(38,6), [Net Weight LBS]) as [Quantity_LBs]
	,CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [Quantity_KGs]
	,null AS [Volume]
	,null as [Volume_UoM]
	,null as [Price]
	,'USD' as [Currency]
	,CONVERT(decimal(38,6), [Net Amount]) AS [Amount]
	,'01/01/1900' AS [InvoiceDate]
	,19000101 as [InvoiceDateKey]	
	,null as [Amount_Currency]
    ,null as [remainsalesfinancial]
	,null as [remainsalesphysical]
	,null as [Remain_Sales_Financial_Quantity_LBs]
	,null as [Remain_Sales_Financial_Quantity_KGs]
	,null as [Remain_Sales_Physical_Quantity_LBs]
	,null as [Remain_Sales_Physical_Quantity_KGs]
	,null as [Returned_Quantity]
	,null as [Returned_Quantity_LBS]
	,null as [Returned_Quantity_KGS]
	,null as [Returned_Amount]
	,null as [SalesLine_Salesman_ID]
	,null as [Customer_Salesman_ID]
	--,CONVERT(decimal(38,4), 0) as [Total_Direct_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Total_Overhead_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [Packaging_Cost_Standard]
	--,CONVERT(decimal(38,4), 0) as [TotalCost]
	,CONVERT(varchar(50),'TEDA') AS [Source]
	, ISNULL(dc.CustomerKey, -1) HistoricCustomerKey
	, ISNULL(dcc.CustomerKey, -1) CustomerKey
	, -1 HistoricInvoiceCustomerKey
	, -1 InvoiceCustomerKey
	, COALESCE(dp.ProductKey, dp2.ProductKey, -1) HistoricProductKey
	, COALESCE(dpc.ProductKey, dpc2.ProductKey, -1) ProductKey
	,-1 as [StandardCostKey]
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	,-1 as [SiteKey]
	, ISNULL(de.EmployeeKey, -1) as [SalesLine_EmployeeKey]
	--, COALESCE(de2.EmployeeKey, de.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, COALESCE(de2.EmployeeKey, deo.EmployeeKey, -1) as [CustAcct_EmployeeKey]
	, -1 as [SalesTaker_EmployeeKey]
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	,ISNULL(dso.SalesOrderKey, -1) as [SalesOrderKey]
	,null as [OnHold]
	,null as [OrderOnHold]
	,null as [HoldCode]
	,null as [HoldReasonCode]
	,null as [SalesOrderLineNumber]
	, CONVERT(datetime2(6), f.[Order Date] ) AS [SalesLineCreatedDate]
	, convert(int, convert(char(8), CONVERT(datetime2(6), f.[Order Date] ),112))	[SalesLineCreatedDateKey]
	--, ISNULL(dms.MarketSegmentationKey, -1) HistoricMarketSegmentationKey  --Per Kevin Y 2026-02-02 historic value not needed
	, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
	,NULL [PurchaseOrderFormNumber]
	,ISNULL(da.AddressKey, -1) [DeliveryAddressKey]

	,case when isnull(dpc.isphantom,'') = 'Yes' 
		THEN 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ Trim(f.[Product Name])
		ELSE 
				'501'
				+'-'+ COALESCE(Trim(f.[Customer No]) + '000000', 'UnknownCustomer')
				+'-'+ COALESCE(x.D365_ProductID, Trim(f.[Product Name]), 'UnknownProduct') 
		END CPCID2
		,TRIM(case when isnull(dpc.isphantom,'') = 'Yes'	
			THEN f.[Product Name]   
			ELSE COALESCE(x.D365_ProductID, f.[Product Name])
			END) as ProductID2
	, dpc.IsPhantom  IsPhantom2


	-- === ADDED: multi-currency conversion columns  ===
	-- Audit: FROM-currency for each conversion basis
	, 'USD' [Txn_Source_Currency]
	, NULL as [Cost_Source_Currency]
	-- Txn basis: Price (base f.[Price])
	, null as [SalesPrice_USD]
	, null as [SalesPrice_EUR]
	, null as [SalesPrice_CNY]
	-- Txn basis: Amount (base null as [Amount])
	, CONVERT(decimal(38,6), [Net Amount]) as [Amount_USD]
	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_EUR]
	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [Amount_CNY]
	-- Txn basis: Returned_Amount (base null as [Returned_Amount])
	, null as [Returned_Amount_USD]
	, null as [Returned_Amount_EUR]
	, null as [Returned_Amount_CNY]
	---- Cost/MST basis: Total_Direct_Cost_Standard (base null as [Total_Direct_Cost_Standard])
	--, null as [Total_Direct_Cost_Standard_USD]
	--, null as [Total_Direct_Cost_Standard_EUR]
	--, null as [Total_Direct_Cost_Standard_CNY]
	---- Cost/MST basis: Total_Overhead_Cost_Standard (base null as [Total_Overhead_Cost_Standard])
	--, null as [Total_Overhead_Cost_Standard_USD]
	--, null as [Total_Overhead_Cost_Standard_EUR]
	--, null as [Total_Overhead_Cost_Standard_CNY]
	---- Cost/MST basis: Packaging_Cost_Standard (base null as [Packaging_Cost_Standard])
	--, null as [Packaging_Cost_Standard_USD]
	--, null as [Packaging_Cost_Standard_EUR]
	--, null as [Packaging_Cost_Standard_CNY]
	---- Cost/MST basis: TotalCost (base null as [TotalCost])
	--, null as [TotalCost_USD]
	--, null as [TotalCost_EUR]
	--, null as [TotalCost_CNY]

-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, CONVERT(decimal(38,6), [Net Amount]) [InvoiceLineAmount]
--	, CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_USD]
--	, erTxnEUR.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_EUR]
--	, erTxnCNY.ExchangeRate * CONVERT(decimal(38,6), [Net Amount]) as [InvoiceLineAmount_CNY]
--	, NULL [InvoiceLineAmountMST]
--	, 'USD' [InvoiceCurrency_Code]
--	, 'LB' as [InvoiceSalesUnit]
--	, [Net Weight LBS] as [InvoiceQty]
--	, CONVERT(decimal(38,6), [Net Weight LBS]) as [InvoiceQuantity_LBs]
--	, CONVERT(decimal(38,6), [Net Weight LBS]) * 0.45359237 as [InvoiceQuantity_KGs]


	-- Rate-missing flags (1 = real conversion needed but no rate row found)
	, 0 as [Txn_USD_Rate_Missing]
	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_EUR_Rate_Missing]
	, CASE WHEN erTxnCNY.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [Txn_CNY_Rate_Missing]
	, null as [Cost_USD_Rate_Missing]
	, null as [Cost_EUR_Rate_Missing]
	, null as [Cost_CNY_Rate_Missing]
	
-- As of 2026-11-18, removed due to duplicates when combining invoice and sales data.
--	, 0 as [InvoiceTxn_USD_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_EUR_Rate_Missing]
--	, CASE WHEN erTxnEUR.ExchangeRate  IS NULL THEN 1 ELSE 0 END as [InvoiceTxn_CNY_Rate_Missing]

from tbl_RESULTSSLSBYYR_TEDA_Thru2025 f
left join [dbo].[XREF_Product_ID] X 
	ON f.[Product Name] = x.Apollo_ProductID  
	  AND '201' = X.Company
	  --AND '101' = case when X.Company='001' then '101' else X.Company end
	  
LEFT JOIN mtbl_EDW_DIM_Account dc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dc.Customer_ID
		AND '501' = dc.CMPNY  --Changed from 201 to 501 for D365
		AND CONVERT(datetime2(6), f.[Order Date] ) between dc.RecordEffectiveStartDate and dc.RecordEffectiveEndDate

LEFT JOIN mtbl_EDW_DIM_Account dcc
	--ON coalesce(y.D365_CustomerID, f.[Customer No])  = dc.Customer_ID
	ON 'A201'+Trim(f.[Customer No])+'000000'  = dcc.Customer_ID
		AND '501' = dcc.CMPNY  --Changed from 201 to 501 for D365
		AND dcc.RecordStatus=1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dp.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp.CMPNY  --Changed from 201 to 501 for D365
		--AND dp.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp.Start_Date and dp.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Product_ID = dp.Product_ID
			  AND p.CMPNY = dp.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp.Start_Date
			       OR (p.Start_Date = dp.Start_Date AND p.ProductKey > dp.ProductKey)))

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dp2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
--		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
LEFT JOIN mtbl_EDW_DIM_Product dp2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dp2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dp2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dp2.CMPNY  --Changed from 201 to 501 for D365
		--AND dp2.Source = 'Legacy'
		AND CONVERT(datetime2(6), f.[Order Date] ) between dp2.Start_Date and dp2.End_Date
		AND NOT EXISTS (SELECT 1
			FROM mtbl_EDW_DIM_Product p
			WHERE p.Search_Name = dp2.Search_Name
			  AND p.CMPNY = dp2.CMPNY
			  AND CONVERT(datetime2(6), f.[Order Date] ) between p.Start_Date and p.End_Date
			  AND (p.Start_Date > dp2.Start_Date
			       OR (p.Start_Date = dp2.Start_Date AND p.ProductKey > dp2.ProductKey)))
		AND dp.ProductKey IS NULL

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
--		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
--		AND dpc.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Product_ID, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc.Product_ID
		AND COALESCE(X.To_Company_D365,'101') = dpc.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc.Source = 'Legacy'
		AND dpc.Record_Status=1
		AND dpc.rn = 1

--  Replaced 2026-10-23 (product lookup returns one row, latest start first; search name only when the product code found nothing); previous join kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Product dpc2
--	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
--		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
--		AND dpc2.Record_Status=1
LEFT JOIN (SELECT *
		, ROW_NUMBER() OVER (PARTITION BY Search_Name, CMPNY ORDER BY Start_Date DESC, ProductKey DESC) AS rn
	FROM mtbl_EDW_DIM_Product
	WHERE Record_Status = 1) dpc2
	ON COALESCE(x.D365_ProductID, f.[Product Name]) = dpc2.Search_Name
		AND COALESCE(X.To_Company_D365,'101') = dpc2.CMPNY  --101 used as all legacy products come in under legal entity 101
		--AND '501' = dpc2.CMPNY  --Changed from 201 to 501 for D365
		--AND dpc2.Source = 'Legacy'
		AND dpc2.Record_Status=1
		AND dpc2.rn = 1
		AND dpc.ProductKey IS NULL

-- 2026-12-28: legacy sales order key from the sales order dimension (company + order number, legacy rows only).
LEFT JOIN dbo.mtbl_EDW_Dim_SalesOrder dso
	ON dso.CMPNY = '501'
		AND dso.SalesOrderId = UPPER(LTRIM(RTRIM(f.[Order No])))
		AND dso.Source = 'Legacy'

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON '501' = dle.CMPNY  --Changed from 201 to 501 for D365
		AND dle.RecordStatus=1


LEFT JOIN mtbl_EDW_DIM_Warehouse dw
	ON '201' = dw.Warehouse_ID

LEFT JOIN [dbo].[tbl_DIM_Accounts] lda --Legacy Account data with Salesman needed
	ON 'A201'+Trim(f.[Customer No])+'000000' = lda.CustomerID
		AND '201' = lda.CMPNY  --Changed from 201 to 501 for D365 -- need to use the legacy company of 201
		AND lda.RecordStatus=1

--  Replaced 2026-10-22 (employee joins by personnel number); previous joins kept below as comments.
--LEFT JOIN mtbl_EDW_DIM_Employee de
--	ON lda.Salesman = de.Employee_Name

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de2
--	ON xrs.D365_SalesmanID = de2.Personnel_Number

--LEFT JOIN mtbl_EDW_DIM_Employee de2
	--ON xrs.D365_SalesmanID = de2.Personnel_Number
--	ON dcc.Salesman_ID = de2.Personnel_Number
--	  AND de2.RecordStatus = 1

--LEFT JOIN [dbo].[XREF_Salesman_ID] xrs
--	ON xrs.Apollo_SalesmanName = lda.Salesman

--LEFT JOIN mtbl_EDW_DIM_Employee de3
--	ON xrs.D365_SalesmanID = de3.Personnel_Number
-- Employee joins by personnel number (2026-10-22): seller, owner of the legacy book, current D365 customer main contact.
LEFT JOIN [dbo].[vw_Legacy_Salesman_Resolution] lsr
	ON lsr.Legacy_Company = lda.CMPNY
	  AND lsr.Salesman = lda.Salesman

LEFT JOIN mtbl_EDW_DIM_Employee de
	ON de.Personnel_Number = lsr.Seller_Personnel_Number
	  AND de.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee deo
	ON deo.Personnel_Number = lsr.Owner_Personnel_Number
	  AND deo.RecordStatus = 1

LEFT JOIN mtbl_EDW_DIM_Employee de2
	ON de2.Personnel_Number = dcc.Salesman_ID
	  AND de2.RecordStatus = 1

--LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dms  --Per Kevin Y 2026-02-02 historic value not needed
--	ON 'A201'+Trim(f.[Customer No])+'000000' = dms.CustomerID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dms.ProductID  --Per Kevin Y 2026-02-02 historic value not needed
--		AND '501' = dms.CMPNY  --Per Kevin Y 2026-02-02 historic value not needed
--		AND f.[Order Date] between dms.RecordEffectiveStartDate and dms.RecordEffectiveEndDate  --Per Kevin Y 2026-02-02 historic value not needed

LEFT JOIN mtbl_EDW_DIM_MarketSegmentation dmsc
	ON 'A201'+Trim(f.[Customer No])+'000000' = dmsc.CustomerID
		AND COALESCE(x.D365_ProductID, f.[Product Name]) = dmsc.ProductID
		AND '501' = dmsc.CMPNY
		AND dmsc.RecordStatus=1

LEFT JOIN (SELECT street
			, city
			, state
			, zipcode
			, country
			, min(AddressKey) AddressKey
			FROM mtbl_EDW_DIM_Address
			WHERE RecordStatus = 1
			GROUP BY street
			, city
			, state
			, zipcode
			, country) da
	ON ISNULL(COALESCE(lda.Address1 + ' ', '') + COALESCE(lda.Address2 + ' ', '') + COALESCE(lda.Address3, '') + COALESCE(lda.Address4, ''),'') = da.street
      AND isnull(lda.[City],'')    = da.City
      AND isnull(lda.[State],'')   = da.State
      AND isnull(lda.[ZIP],'')     = da.ZipCode
      AND isnull(lda.[Country],'') = da.Country


LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnEUR
	ON erTxnEUR.fromcurrencycode = 'USD'
		AND erTxnEUR.tocurrencycode   = 'EUR'
		AND erTxnEUR.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[Invoice Date] ) 
			between erTxnEUR.validfrom and erTxnEUR.validto

LEFT JOIN WH_Raw.dbo.vwExchangeRate erTxnCNY
	ON erTxnCNY.fromcurrencycode = 'USD'
		AND erTxnCNY.tocurrencycode   = 'CNY'
		AND erTxnCNY.exchangeratetype = 'Historical average rate'  --Per Kevin Y on 2026-07-22
		AND CONVERT(datetime2(6), f.[Invoice Date] ) 
			between erTxnCNY.validfrom and erTxnCNY.validto

--left outer join vw360_Dim_Account on
--'A201'+tbl_RESULTSSLSBYYR_TEDA.[Customer No]+'000000'  = vw360_Dim_Account.CustomerID

--left outer join vw360_Dim_Product on
--tbl_RESULTSSLSBYYR_TEDA.[Product Name]= vw360_Dim_Product.Product_Code

--where 
--[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
--and isNull([Invoice No],'0')<>'0'
--and CAST([Invoice Date] as date)>= '01/01/2023'

where 
[Customer No] not in ('68600F','68700F','69600F','N06044','N08032','N09900','C1E201')
and isNull([Invoice No],'0')<>'0'
GO


