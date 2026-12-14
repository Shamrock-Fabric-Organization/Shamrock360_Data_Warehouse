

-----SON, PON, PBO in inventrefid  , also TON - transfer orders but no dim for that
CREATE OR ALTER          VIEW [dbo].[tbl_Fact_QualityOrderLineResults] as
with iqot as
(

select
iqot.dataareaid 
, iqot.qualityorderid
, iqot.accountrelation
, iqot.inventdimid
, iqot.inventrefid
, iqot.inventreftransid
, iqot.inventtransid
, iqot.itemid
, iqot.itemsamplingid
, iqot.oprnum
, iqot.orderstatus
, iqot.orderstatus_$label
, iqot.qty
, iqot.referencetype
, iqot.referencetype_$label
, iqot.routeid
, iqot.routeoprid
, iqot.testgroupid
, iqot.validatedbyworker
, iqot.validateddatetime
, iqot.wrkctrid
, id.inventsiteid
, id.inventlocationid
, id.inventbatchid
, id.inventserialid
, id.licenseplateid
, id.wmslocationid
, id.inventstatusid

from WH_Raw.dbo.inventqualityordertable iqot
  join WH_Raw.dbo.inventdim id
    on iqot.inventdimid = id.inventdimid
      and iqot.dataareaid = id.dataareaid
)
, workcenterdata as
(
SELECT DISTINCT pjr.dataareaid
	,pjr.prodid
	,pjr.oprnum
	,pjr.oprpriority
	,pjr.oprpriority_$label
	, pjr.wrkctrid
FROM WH_Raw.dbo.prodroutejob pjr
JOIN (
	SELECT dataareaid
		,prodid
		,oprpriority
		,max(oprnum) moprnum
	FROM WH_Raw.dbo.prodroutejob
	WHERE oprpriority = 0
	GROUP BY dataareaid
		,prodid
		,oprpriority
	) mpjr
	ON pjr.dataareaid = mpjr.dataareaid
		AND pjr.prodid = mpjr.prodid
		AND pjr.oprpriority = mpjr.oprpriority
		AND pjr.oprnum = mpjr.moprnum
)
select 
r.dataareaid CMPNY
, r.qualityorderid
, r.testsequence
, r.linenum
, r.testid
, tt.[DESCRIPTION]                          AS TestDescription
, tt.testtype_$label                        AS TestType      -- 0=Fraction, 1=Integer, 2=Variable
, l.qmsskiptest
, l.qmsskiptest_$label
, r.testresult
, r.testresult_$label
, r.testresultquantity
, CASE WHEN l.qmsskiptest = 1 THEN NULL ELSE r.testresultvalueoutcome END testresultvalueoutcome
, r.testresultvaluereal
, l.lowerlimit
, l.lowertolerance
, l.pdsattribvalue
, l.pdsbatchattribid
, l.pdsorderlineresult
, l.standardvalue
, l.testinstrumentid
, l.testunitid
, l.upperlimit
, l.uppertolerance
, l.variableid
, l.variableoutcomeidstandard
, i.inventrefid
, i.inventsiteid
, i.inventlocationid
, i.inventbatchid
, i.inventserialid
, i.licenseplateid
, i.wmslocationid
, i.inventstatusid
, l.createddatetime LineCreatedDateTime
, convert(int, convert(char(8), l.createddatetime, 112)) LineCreatedDateKey
, i.validatedbyworker
, i.validateddatetime ValidatedDateTime
, convert(int, convert(char(8), i.validateddatetime, 112)) ValidatedDateKey
, i.accountrelation
, wc.wrkctrid
, i.testgroupid
		,ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
		,ISNULL(dp.ProductKey, -1) ProductKey
		,ISNULL(dpbo.ProductionBatchOrderKey, -1) ProductionBatchOrderKey
		,ISNULL(dpo.PurchaseOrderKey, -1) PurchaseOrderKey
		,ISNULL(dso.SalesOrderKey, -1) SalesOrderKey
		,ISNULL(dr.RouteKey, -1) RouteKey
		,ISNULL(ds.SiteKey, -1) SiteKey
		,ISNULL(dw.WarehouseKey, -1) WarehouseKey
		,ISNULL(db.BatchKey, -1) BatchKey

		, COALESCE(dsn.SerialNumberKey, dsnu.SerialNumberKey, -1) SerialNumberKey
		,ISNULL(dv.VendorKey, -1) VendorKey
		,ISNULL(dc.CustomerKey, -1) CustomerKey
		-- 2026-12-08: added CustAcct_EmployeeKey (owner of the customer account, unknown member -1)
		, ISNULL(dect.EmployeeKey, -1) CustAcct_EmployeeKey
		-- 2026-12-11: added MarketSegmentationKey (market segment of the customer account, item and company; current version; unknown member -1). Same definition as tbl_Fact_Sales, tbl_Fact_Customer_Invoices and tbl_Fact_CustomerPackingSlipTransactions.
		, ISNULL(dmsc.MarketSegmentationKey, -1) MarketSegmentationKey
		,ISNULL(dwc.WorkCenterKey, -1) WorkCenterKey
		,ISNULL(dtg.TestGroupKey, -1) TestGroupKey
, i.orderstatus_$label QuaityOrderStatus
from WH_Raw.dbo.inventqualityorderlineresults r
  join WH_Raw.dbo.inventqualityorderline l
    on r.testsequence = l.testsequence
      and r.qualityorderid = l.qualityorderid
      and r.dataareaid = l.dataareaid
  join iqot i
    on r.qualityorderid = i.qualityorderid
      and r.dataareaid = i.dataareaid

	-- Test definition (describes what is being tested)
	JOIN [WH_Raw].[dbo].[INVENTTESTTABLE] tt
		ON  tt.[DATAAREAID] = l.[DATAAREAID]
		AND tt.[TESTID]     = l.[TESTID]

	LEFT join workcenterdata wc
		ON r.dataareaid = wc.dataareaid
		  AND i.inventrefid = wc.prodid

	LEFT JOIN WH_Transform.dbo.tbl_DIM_Warehouse dw
		ON i.dataareaid = dw.CMPNY
			AND i.inventlocationid = dw.Warehouse_ID
			AND dw.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Site ds
		ON i.inventsiteid = ds.Site_ID
			AND i.dataareaid = ds.CMPNY
			AND ds.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Batch db
		ON i.inventbatchid = db.BatchID
			AND i.dataareaid = db.CMPNY
			AND db.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Route dr
		ON i.routeid = dr.RouteID
			AND i.dataareaid = dr.CMPNY
			AND dr.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Legal_Entity dle
		ON r.dataareaid = dle.CMPNY
			AND dle.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dp
		ON i.itemid = dp.Product_ID
			AND i.dataareaid = dp.CMPNY
			AND dp.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_ProductionBatchOrder dpbo
		ON i.inventrefid = dpbo.ProductionBatchOrder
			AND i.dataareaid = dpbo.CMPNY
			AND dpbo.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_PurchaseOrder dpo
		ON i.inventrefid = dpo.PurchaseOrderNumber
			AND i.dataareaid = dpo.CMPNY
			AND dpo.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_SalesOrder dso
		ON i.inventrefid = dso.SalesOrderId
			AND i.dataareaid = dso.CMPNY
			AND dso.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_SerialNumber dsn
		ON i.inventserialid = dsn.SerialNumber
			AND i.dataareaid = dsn.CMPNY
			AND i.itemid = dsn.ProductID
			AND dsn.RecordStatus=1

	LEFT JOIN WH_Transform.dbo.vw_DIM_SerialNumber_Unambiguous dsnu
		ON i.inventserialid = dsnu.SerialNumber
			AND i.dataareaid = dsnu.CMPNY
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Vendor dv
		ON i.accountrelation = dv.Vendor_ID
			AND i.dataareaid = dv.CMPNY
			AND dv.RecordStatus=1
	LEFT JOIN WH_Transform.dbo.tbl_DIM_Customer dc
		ON i.accountrelation = dc.Customer_ID
			AND i.dataareaid = dc.CMPNY
			AND dc.RecordStatus=1

-- 2026-12-08: joins for CustAcct_EmployeeKey. Sales owner definition (tbl_Fact_Sales): main contact of the customer account (accountrelation is a customer only on some rows), then the sales responsible of the sales order when inventrefid is a sales order, but only when the row has a customer account (CT.accountnum IS NOT NULL), as tbl_Fact_Sales does with its INNER JOIN to CustTable; a row whose accountrelation is a vendor id or blank gets -1. LEFT joins on unique keys: the row count does not change.
LEFT JOIN WH_Raw.dbo.CustTable CT
	ON i.accountrelation = CT.accountnum
		AND i.dataareaid = CT.dataareaid

LEFT JOIN WH_Raw.dbo.hcmworker HCMct
	ON CT.maincontactworker = HCMct.recid

LEFT JOIN WH_Raw.dbo.SalesTable st
	ON i.inventrefid = st.salesid
		AND i.dataareaid = st.dataareaid

LEFT JOIN WH_Raw.dbo.hcmworker HCM
	ON st.workersalesresponsible = HCM.recid

LEFT JOIN WH_Transform.dbo.tbl_DIM_Employee dect
	ON coalesce(HCMct.personnelnumber, CASE WHEN CT.accountnum IS NOT NULL THEN HCM.personnelnumber END) = dect.Personnel_Number
		AND dect.RecordStatus=1

-- 2026-12-11: join for MarketSegmentationKey. Same join tbl_Fact_Sales, tbl_Fact_Customer_Invoices and tbl_Fact_CustomerPackingSlipTransactions use: customer account, item, company, RecordStatus = 1.
-- Customer: accountrelation when it is a customer account (CT), else the customer of the sales order in inventrefid (st), else none. A row without one customer and an item gets -1. LEFT join: no match gives -1 and the row stays.
LEFT JOIN WH_Transform.dbo.tbl_DIM_MarketSegmentation dmsc
	ON COALESCE(CT.accountnum, st.custaccount) = dmsc.CustomerID
		AND i.itemid = dmsc.ProductID
		AND i.dataareaid = dmsc.CMPNY
		AND dmsc.RecordStatus=1

	LEFT JOIN WH_Transform.dbo.tbl_DIM_WorkCenter dwc
		ON wc.wrkctrid = dwc.WorkCenterID
			AND wc.dataareaid = dwc.CMPNY
			AND dwc.RecordStatus=1

	LEFT JOIN WH_Transform.dbo.tbl_DIM_TestGroup dtg
		ON i.testgroupid = dtg.TestGroupId
			AND i.dataareaid = dtg.CMPNY
			AND dtg.RecordStatus=1
