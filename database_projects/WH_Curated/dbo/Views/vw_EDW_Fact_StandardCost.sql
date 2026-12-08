CREATE  OR ALTER         VIEW [dbo].[vw_EDW_Fact_StandardCost]
AS
with stdcost as
(
SELECT distinct  s.[PRODUCT CODE]
      ,convert(decimal(38,6), s.[MATERIAL COST/LB]) [MATERIAL COST/LB]
      ,convert(decimal(38,6), s.[LABOR COST/LB]) [LABOR COST/LB]
      ,convert(decimal(38,6), s.[UTILITY COST/LB]) [UTILITY COST/LB]
      ,convert(decimal(38,6), s.[OS PROCESSING COST/LB]) [OS PROCESSING COST/LB]
      ,convert(decimal(38,6), s.[PACKAGING COST/LB]) [PACKAGING COST/LB]
      ,convert(decimal(38,6), s.[OVERHEAD COST/LB]) [OVERHEAD COST/LB]
FROM [dbo].[legacy_tbl_Dim_StandardCost]  s
),
Product_XREF as
(
select [Company], [Apollo_ProductID], [D365_ProductID], [To_Company_D365]
from [dbo].[XREF_Product_ID]
where Company='001'
union all
select [Company], [Apollo_ProductID], [D365_ProductID], [To_Company_D365]
from [dbo].[XREF_Product_ID]
where Company<>'001'
and Apollo_ProductID not in 
	(
	select [Apollo_ProductID]
	from [dbo].[XREF_Product_ID]
	where Company='001'
	)  
)

select CMPNY
, Product_ID
, NULL LegacyProductCode
, SiteID
, ActivationDate
, EndDate
, Costing_Version
, CurrentActiveCost
, RecordEffectiveStartDate
, RecordEffectiveEndDate
, RecordStatus
, Direct_Material_Cost_Standard
, Direct_Material_Cost_Standard_USD
, Direct_Material_Cost_Standard_EUR
, Direct_Material_Cost_Standard_CNY
, Packaging_Cost_Standard
, Packaging_Cost_Standard_USD
, Packaging_Cost_Standard_EUR
, Packaging_Cost_Standard_CNY
, Direct_Labor_Cost_Standard
, Direct_Labor_Cost_Standard_USD
, Direct_Labor_Cost_Standard_EUR
, Direct_Labor_Cost_Standard_CNY
, Direct_Utility_Cost_Standard
, Direct_Utility_Cost_Standard_USD
, Direct_Utility_Cost_Standard_EUR
, Direct_Utility_Cost_Standard_CNY
, Overhead_Warehouse_Cost_Standard
, Overhead_Warehouse_Cost_Standard_USD
, Overhead_Warehouse_Cost_Standard_EUR
, Overhead_Warehouse_Cost_Standard_CNY
, Overhead_Indirect_Supervisor_Cost_Standard
, Overhead_Indirect_Supervisor_Cost_Standard_USD
, Overhead_Indirect_Supervisor_Cost_Standard_EUR
, Overhead_Indirect_Supervisor_Cost_Standard_CNY
, Overhead_Quality_Cost_Standard
, Overhead_Quality_Cost_Standard_USD
, Overhead_Quality_Cost_Standard_EUR
, Overhead_Quality_Cost_Standard_CNY
, Overhead_Maintenance_Cost_Standard
, Overhead_Maintenance_Cost_Standard_USD
, Overhead_Maintenance_Cost_Standard_EUR
, Overhead_Maintenance_Cost_Standard_CNY
, Overhead_Manufacturing_Admin_Cost_Standard
, Overhead_Manufacturing_Admin_Cost_Standard_USD
, Overhead_Manufacturing_Admin_Cost_Standard_EUR
, Overhead_Manufacturing_Admin_Cost_Standard_CNY
, Overhead_Depreciation_Cost_Standard
, Overhead_Depreciation_Cost_Standard_USD
, Overhead_Depreciation_Cost_Standard_EUR
, Overhead_Depreciation_Cost_Standard_CNY
, Overhead_Miscellaneous_Manufacturing_Cost_Standard
, Overhead_Miscellaneous_Manufacturing_Cost_Standard_USD
, Overhead_Miscellaneous_Manufacturing_Cost_Standard_EUR
, Overhead_Miscellaneous_Manufacturing_Cost_Standard_CNY
, Outside_Processing_Cost_Standard
, Outside_Processing_Cost_Standard_USD
, Outside_Processing_Cost_Standard_EUR
, Outside_Processing_Cost_Standard_CNY
, Total_Direct_Cost_Standard
, Total_Direct_Cost_Standard_USD
, Total_Direct_Cost_Standard_EUR
, Total_Direct_Cost_Standard_CNY
, Total_Overhead_Cost_Standard
, Total_Overhead_Cost_Standard_USD
, Total_Overhead_Cost_Standard_EUR
, Total_Overhead_Cost_Standard_CNY
, TotalCost
, TotalCost_USD
, TotalCost_EUR
, TotalCost_CNY
, accountingcurrency
, Source
, StandardCostKey
, Legal_EntityKey
, HistoricalProductKey
, ProductKey
, SiteKey
, ActivationDateKey
, EndDateKey
, RecordEffectiveEndDateKey
, Cost_Source_Currency
, Cost_Rate_Date
, Cost_USD_Rate_Missing
, Cost_EUR_Rate_Missing
, Cost_CNY_Rate_Missing

from tbl_Fact_StandardCost

UNION ALL

SELECT  '101' CMPNY
    , x.D365_ProductID ProductID
    , s.[PRODUCT CODE]  LegacyProductCode
    , null SiteId
    , null ActivationDate
    , null EndDate
    , null Costing_Version
    , 1 CurrentActiveCost
    ,convert(datetime2(3), '01/01/1900') RecordEffectiveStartDate
    ,convert(datetime2(3), '12/31/2099') RecordEffectiveEndDate
    ,convert(int, 1) RecordStatus
    ,s.[MATERIAL COST/LB]       Direct_Material_Cost_Standard
    ,convert(decimal(38,6), s.[MATERIAL COST/LB]) Direct_Material_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Direct_Material_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Direct_Material_Cost_Standard_CNY
    ,s.[PACKAGING COST/LB]      Packaging_Cost_Standard
    ,convert(decimal(38,6), s.[PACKAGING COST/LB]) Packaging_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Packaging_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Packaging_Cost_Standard_CNY
    ,s.[LABOR COST/LB]          Direct_Labor_Cost_Standard
    ,convert(decimal(38,6), s.[LABOR COST/LB]) Direct_Labor_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Direct_Labor_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Direct_Labor_Cost_Standard_CNY
    ,s.[UTILITY COST/LB]        Direct_Utility_Cost_Standard
    ,convert(decimal(38,6), s.[UTILITY COST/LB]) Direct_Utility_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Direct_Utility_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Direct_Utility_Cost_Standard_CNY
    ,s.[OVERHEAD COST/LB]       Overhead_Warehouse_Cost_Standard
    ,convert(decimal(38,6), s.[OVERHEAD COST/LB]) Overhead_Warehouse_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Warehouse_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Warehouse_Cost_Standard_CNY
    , NULL Overhead_Indirect_Supervisor_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Indirect_Supervisor_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Indirect_Supervisor_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Indirect_Supervisor_Cost_Standard_CNY
    , NULL Overhead_Quality_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Quality_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Quality_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Quality_Cost_Standard_CNY
    , NULL Overhead_Maintenance_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Maintenance_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Maintenance_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Maintenance_Cost_Standard_CNY
    , NULL Overhead_Manufacturing_Admin_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Manufacturing_Admin_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Manufacturing_Admin_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Manufacturing_Admin_Cost_Standard_CNY
    , NULL Overhead_Depreciation_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Depreciation_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Depreciation_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Depreciation_Cost_Standard_CNY
    , NULL Overhead_Miscellaneous_Manufacturing_Cost_Standard
    ,convert(decimal(38,6), NULL) Overhead_Miscellaneous_Manufacturing_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Overhead_Miscellaneous_Manufacturing_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Overhead_Miscellaneous_Manufacturing_Cost_Standard_CNY
    ,s.[OS PROCESSING COST/LB]  Outside_Processing_Cost_Standard
    ,convert(decimal(38,6), s.[OS PROCESSING COST/LB]) Outside_Processing_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Outside_Processing_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Outside_Processing_Cost_Standard_CNY

    , (s.[MATERIAL COST/LB] + s.[LABOR COST/LB] + s.[UTILITY COST/LB]) Total_Direct_Cost_Standard
    ,convert(decimal(38,6), (s.[MATERIAL COST/LB] + s.[LABOR COST/LB] + s.[UTILITY COST/LB])) Total_Direct_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Total_Direct_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Total_Direct_Cost_Standard_CNY
    , (s.[OVERHEAD COST/LB] + s.[OS PROCESSING COST/LB]) Total_Overhead_Cost_Standard
    ,convert(decimal(38,6), (s.[OVERHEAD COST/LB] + s.[OS PROCESSING COST/LB])) Total_Overhead_Cost_Standard_USD
    ,convert(decimal(38,6), NULL) Total_Overhead_Cost_Standard_EUR
    ,convert(decimal(38,6), NULL) Total_Overhead_Cost_Standard_CNY
    , (s.[MATERIAL COST/LB] + s.[LABOR COST/LB] + s.[UTILITY COST/LB] + s.[OVERHEAD COST/LB] + s.[OS PROCESSING COST/LB] + s.[PACKAGING COST/LB]) TotalCost
    ,convert(decimal(38,6), (s.[MATERIAL COST/LB] + s.[LABOR COST/LB] + s.[UTILITY COST/LB] + s.[OVERHEAD COST/LB] + s.[OS PROCESSING COST/LB] + s.[PACKAGING COST/LB])) TotalCost_USD
    ,convert(decimal(38,6), NULL) TotalCost_EUR
    ,convert(decimal(38,6), NULL) TotalCost_CNY
    ,'USD' accountingcurrency
    ,'Legacy' Source

	, ISNULL(dsc.StandardCostKey, -1) as StandardCostKey
	, ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
	, ISNULL(dp.ProductKey, -1) HistoricProductKey
	, ISNULL(dpc.ProductKey, -1) ProductKey
    , -1 SiteKey
    , 19000101 ActivationDateKey
    , 20991231 EndDateKey
    , 20991231 RecordEffectiveEndDateKey
    -- 2026-11-30: legacy rows have no ActivationDate, so no rate date. The cost per pound is in USD: _USD equals the cost, _EUR and _CNY are NULL and flagged.
    , 'USD' Cost_Source_Currency
    , convert(date, NULL) Cost_Rate_Date
    , 0 Cost_USD_Rate_Missing
    , 1 Cost_EUR_Rate_Missing
    , 1 Cost_CNY_Rate_Missing

  FROM stdcost  s

 left join Product_XREF X 
	ON s.[PRODUCT CODE] = x.Apollo_ProductID  
	  --AND case when s.Cmpny = '002' then '001' else s.Cmpny end = X.Company  --case statement not used as the XRef has the legacy company values = X.Company

LEFT JOIN mtbl_EDW_DIM_Product p
    ON  x.D365_ProductID = p.Product_ID
        AND '101'      = p.CMPNY
        AND p.record_status = 1

LEFT JOIN mtbl_EDW_DIM_Product dp
        ON  x.D365_ProductID = dp.Product_ID
          AND '101'      = dp.CMPNY
          AND dp.record_status = 1

LEFT JOIN mtbl_EDW_DIM_Product dpc
        ON  x.D365_ProductID = dpc.Product_ID
          AND '101'      = dpc.CMPNY
          AND dpc.record_status = 1

LEFT JOIN mtbl_EDW_DIM_Legal_Entity dle
	ON '101' = dle.CMPNY
		AND dle.RecordStatus=1

LEFT JOIN mtbl_EDW_DIM_StandardCost dsc
	ON s.[PRODUCT CODE] = dsc.LegacyProductCode
		--AND CASE WHEN s.Cmpny in ('001','002') then '101' 
		-- WHEN s.Cmpny = '101' THEN '301'  
		-- WHEN s.Cmpny = '201' THEN '501'
		-- WHEN s.CMPNY = '999' THEN '301'
		-- else s.Cmpny end = dsc.CMPNY
		AND dsc.RecordStatus=1
