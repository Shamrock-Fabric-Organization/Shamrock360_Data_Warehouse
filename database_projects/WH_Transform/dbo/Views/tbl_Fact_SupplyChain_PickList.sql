
----PickList Data
CREATE OR ALTER      VIEW [dbo].[tbl_Fact_SupplyChain_PickList] 
AS 
SELECT  
    pjt.dataareaid CMPNY
    ,pjt.ProdId
    ,pt.itemid
    ,pjt.JournalId
    ,pjb.inventtransid LotID
    ,pjb.transdate
    --, pjt.posteddatetime  --Sean C may want to add this column from chat on 2026-01-28
    ,pjb.itemid  resource
    ,pjb.bomproposal
    , CASE
         WHEN pjb.bomunitid = 'lb' THEN 1                                               -- already in LB
         WHEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) IS NOT NULL THEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor)  -- direct sales-unit -> LB conversion
         ELSE (case when pjb.bomunitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * pjb.bomproposal      BomProposal_LBs

     , CASE
         WHEN pjb.bomunitid = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when pjb.bomunitid = 'lb' then 1 else coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * pjb.bomproposal      BomProposal_KGs
    ,pjb.bomconsump
    , CASE
         WHEN pjb.bomunitid = 'lb' THEN 1                                               -- already in LB
         WHEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) IS NOT NULL THEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor)  -- direct sales-unit -> LB conversion
         ELSE (case when pjb.bomunitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * pjb.bomconsump      BomConsump_LBs

     , CASE
         WHEN pjb.bomunitid = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when pjb.bomunitid = 'lb' then 1 else coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * pjb.bomconsump      BomConsump_KGs
    ,pjb.bomunitid
    ,pjb.endconsump
    ,pjb.endconsump_$label
    ,pjb.matchid
    ,pjb.voucher
    ,pjb.bomscrap
    , CASE
         WHEN pjb.bomunitid = 'lb' THEN 1                                               -- already in LB
         WHEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) IS NOT NULL THEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor)  -- direct sales-unit -> LB conversion
         ELSE (case when pjb.bomunitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * pjb.bomscrap     BomScrap_LBs

     , CASE
         WHEN pjb.bomunitid = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when pjb.bomunitid = 'lb' then 1 else coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * pjb.bomscrap     BomScrap_KGs
    ,pjb.errorcause
    ,pjb.errorcause_$label
    ,pjb.inventproposal
    , CASE
         WHEN pjb.bomunitid = 'lb' THEN 1                                               -- already in LB
         WHEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) IS NOT NULL THEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor)  -- direct sales-unit -> LB conversion
         ELSE (case when pjb.bomunitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * pjb.inventproposal    InventProposal_LBs

     , CASE
         WHEN pjb.bomunitid = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when pjb.bomunitid = 'lb' then 1 else coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * pjb.inventproposal     InventProposal_KGs
    ,pjb.inventconsump
    , CASE
         WHEN pjb.bomunitid = 'lb' THEN 1                                               -- already in LB
         WHEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) IS NOT NULL THEN coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor)  -- direct sales-unit -> LB conversion
         ELSE (case when pjb.bomunitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
       END * pjb.inventconsump    InventConsump_LBs

     , CASE
         WHEN pjb.bomunitid = 'kg' THEN 1                                               -- already in KG
         WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct sales-unit -> KG conversion
         ELSE (case when pjb.bomunitid = 'lb' then 1 else coalesce(UOMC_lb.UOMConversionFactor, UOMC_lb_generic.UOMConversionFactor) end ) * 0.45359237  -- fallback: convert LBs -> KG
       END * pjb.inventconsump     InventConsump_KGs
    ,pjb.InventTransChildRefId InventoryNumber
    ,pjb.oprnum
    ,pjb.position
    ,pt.inventdimid
    ,pjt.journaltype_$Label

    , ISNULL(dle.Legal_EntityKey, -1) Legal_EntityKey
    , ISNULL(dp.ProductKey, -1) ProductKey
    , ISNULL(dpbo.ProductionBatchOrderKey, -1) ProductionBatchOrderKey
	, ISNULL(ds.SiteKey, -1) SiteKey
	, ISNULL(dw.WarehouseKey, -1) WarehouseKey
	, ISNULL(db.BatchKey, -1) BatchKey
	, ISNULL(dr.RouteKey, -1) RouteKey

FROM WH_Raw.dbo.ProdJournalTable pjt
JOIN WH_Raw.dbo.prodtable pt
    ON pjt.dataareaid = pt.dataareaid
      AND pjt.prodid = pt.prodid
JOIN WH_Raw.dbo.prodjournalbom pjb
    ON pjt.dataareaid = pjb.dataareaid
      AND pjt.journalid = pjb.journalid


LEFT JOIN WH_Raw.dbo.InventDim id
	ON pt.inventdimid = id.inventdimid
		AND pt.dataareaid = id.DataAreaId

LEFT JOIN WH_Transform.dbo.tbl_DIM_Warehouse dw
	ON pt.dataareaid = dw.CMPNY
		AND ID.inventlocationid = dw.Warehouse_ID
		AND dw.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Site ds
	ON ID.inventsiteid = ds.Site_ID
		AND pt.dataareaid = ds.CMPNY
		AND ds.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Batch db
	ON ID.inventbatchid = db.BatchID
		AND pt.dataareaid = db.CMPNY
		AND db.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Route dr
	ON pt.routeid = dr.RouteID
		AND pt.dataareaid = dr.CMPNY
		AND db.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Legal_Entity dle
	ON pjt.dataareaid = dle.CMPNY
		AND dle.RecordStatus=1


LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dp
	ON pt.itemid = dp.Product_ID
		AND pjt.dataareaid = dp.CMPNY
		AND dp.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Product dpc
	ON pjb.itemid = dpc.Product_ID
		AND pjt.dataareaid = dpc.CMPNY
		AND dpc.RecordStatus=1

LEFT JOIN WH_Transform.dbo.tbl_DIM_ProductionBatchOrder dpbo
	ON pjt.ProdId = dpbo.ProductionBatchOrder
		AND pjt.dataareaid = dpbo.CMPNY
		AND dpbo.RecordStatus=1

LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_lb
    ON dpc.BaseItemProduct = UOMC_lb.product
	    AND pjb.bomunitid = UOMC_lb.SYMBOLFROM
		AND UOMC_lb.SYMBOLTO = 'lb'

LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_lb_generic
    ON UOMC_lb_generic.product = 0
	    AND pjb.bomunitid = UOMC_lb_generic.SYMBOLFROM
		AND UOMC_lb_generic.SYMBOLTO = 'lb'
 
 LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_kg
     ON dpc.BaseItemProduct = UOMC_kg.product
         AND pjb.bomunitid = UOMC_kg.SYMBOLFROM
         AND UOMC_kg.SYMBOLTO = 'kg'

----where pjt.prodid = 'PBO0001075'
----order by 2,1,3

----where pjt.prodid = 'PBO0001075'
----order by 2,1,3
