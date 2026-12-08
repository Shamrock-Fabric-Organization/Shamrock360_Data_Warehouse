
CREATE OR ALTER      VIEW [dbo].[vw_stage_DIM_QualityOrder_incoming]			
AS			
SELECT 			
    ABS(CAST(CAST(
    HASHBYTES('SHA2_256', 
        CONCAT(
            CAST(NEWID() AS VARCHAR(36)), '|'
            ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
            ,CAST(NEWID() AS VARCHAR(36)), '|'
            -- Add row-specific data for extra uniqueness
            ,CAST(iqot.qualityorderid AS VARCHAR(100))
        )
    ) AS BINARY(8)) AS BIGINT)) AS QualityOrderKey
	, iqot.dataareaid CMPNY
	, isnull(iqot.qualityorderid,'') QualityOrderID
	--, iqot.accountrelation
	, iqot.inventrefid
	, iqot.inventreftransid
	, iqot.itemid  ProductID
	, iqot.itemsamplingid
	, iqot.oprnum
	, iqot.orderstatus
	, iqot.orderstatus_$label
	, iqot.qty
	-- 2026-11-25: added qty_LBs and qty_KGs: qty in the item's inventory unit (InventTableModule moduletype 0, ITMinv.unitid) converted with vwUnitOfMeasureConversion, same pattern as the existing LBs / KGs columns; NULL when no conversion exists
	, CAST(CASE
		WHEN ITMinv.unitid = 'lb' THEN 1                                               -- already in LB
		WHEN UOMC_lb.UOMConversionFactor IS NOT NULL THEN UOMC_lb.UOMConversionFactor  -- direct unit -> LB conversion
		ELSE (case when ITMinv.unitid = 'kg' then 1 else UOMC_kg.UOMConversionFactor end) * 2.20462262185 -- fallback: convert KG -> LB (1 / 0.45359237)
	  END * iqot.qty AS decimal(38,6)) qty_LBs
	, CAST(CASE
		WHEN ITMinv.unitid = 'kg' THEN 1                                               -- already in KG
		WHEN UOMC_kg.UOMConversionFactor IS NOT NULL THEN UOMC_kg.UOMConversionFactor  -- direct unit -> KG conversion
		ELSE (case when ITMinv.unitid = 'lb' then 1 else UOMC_lb.UOMConversionFactor end) * 0.45359237  -- fallback: convert LBs -> KG
	  END * iqot.qty AS decimal(38,6)) qty_KGs
	, iqot.referencetype
	, iqot.referencetype_$label
	, iqot.routeid
	, iqot.testgroupid

	,'D365FO'	 Source
	,NULL	 RecordEffectiveStartDate
	,NULL	 RecordEffectiveEndDate
	,NULL	 RecordStatus

from WH_Raw.dbo.inventqualityordertable iqot
-- 2026-11-25: item, inventory-unit and unit conversion joins for qty_LBs and qty_KGs (item iqot.itemid, company iqot.dataareaid)
LEFT JOIN WH_Raw.dbo.InventTable ITconv
	ON iqot.itemid = ITconv.itemid
		AND iqot.dataareaid = ITconv.dataareaid
LEFT JOIN WH_Raw.dbo.InventTableModule ITMinv
	ON iqot.itemid = ITMinv.itemid
		AND iqot.dataareaid = ITMinv.dataareaid
		AND ITMinv.moduletype = 0
LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_lb
	ON ITconv.product = UOMC_lb.product
		AND ITMinv.unitid = UOMC_lb.SYMBOLFROM
		AND UOMC_lb.SYMBOLTO = 'lb'
LEFT JOIN WH_Raw.dbo.vwUnitOfMeasureConversion UOMC_kg
	ON ITconv.product = UOMC_kg.product
		AND ITMinv.unitid = UOMC_kg.SYMBOLFROM
		AND UOMC_kg.SYMBOLTO = 'kg'


UNION ALL

SELECT -1 [QualityOrderKey]
, 'Unknown' CMPNY
, 'Unknown' QualityOrderID

	, NULL inventrefid
	, NULL inventreftransid
	, NULL ProductID
	, NULL itemsamplingid
	, NULL oprnum
	, NULL orderstatus
	, NULL orderstatus_$label
	, NULL qty
	-- 2026-11-25: added qty_LBs and qty_KGs (Unknown row)
	, NULL qty_LBs
	, NULL qty_KGs
	, NULL referencetype
	, NULL referencetype_$label
	, NULL routeid
	, NULL testgroupid

, 'D365FO' [Source]
, NULL [RecordEffectiveStartDate]
, NULL [RecordEffectiveEndDate]
, NULL [RecordStatus]
