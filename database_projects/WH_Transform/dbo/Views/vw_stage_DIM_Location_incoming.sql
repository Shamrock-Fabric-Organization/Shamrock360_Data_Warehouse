CREATE OR ALTER VIEW [dbo].[vw_stage_DIM_Location_incoming]
AS
SELECT
    ABS(CAST(CAST(
    HASHBYTES('SHA2_256',
        CONCAT(
            CAST(NEWID() AS VARCHAR(36)), '|'
            ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
            ,CAST(NEWID() AS VARCHAR(36)), '|'
            -- Add row-specific data for extra uniqueness
            ,CAST(l.dataareaid AS VARCHAR(100)), '|'
            ,CAST(l.inventlocationid AS VARCHAR(100)), '|'
            ,CAST(l.wmslocationid AS VARCHAR(100))
        )
    ) AS BINARY(8)) AS BIGINT)) AS LocationKey
	,l.dataareaid AS CMPNY
	,l.inventlocationid AS Warehouse_ID
	,l.wmslocationid AS Location_ID
	,l.inventlocationid + '-' + l.wmslocationid AS LocationLabel
	,w.name AS Warehouse_Name
	,w.inventsiteid AS Site_ID
	,s.name AS Site_Name
	,l.zoneid AS Zone_ID
	,l.additionalzone1 AS AdditionalZone1
	,l.additionalzone2 AS AdditionalZone2
	,CAST(l.sortcode AS bigint) AS SortCode
	,l.locprofileid AS LocationProfile_ID
	,p.locprofilename AS LocationProfile_Name
	,CAST(p.cyclecountable AS int) AS IsCycleCountable
	,p.locformatid AS LocationFormat
	,p.loctype AS ProfileLocationType
	,CAST(p.lpcontrolled AS int) AS IsLicensePlateControlled
	,l.lastcountedutcdatetime AS D365_LastCountUTC
	,'D365FO' AS Source
	,CONVERT(DATETIME2(3), NULL) AS RecordEffectiveStartDate
	,CONVERT(DATETIME2(3), NULL) AS RecordEffectiveEndDate
	,CONVERT(INT, NULL) AS RecordStatus
FROM WH_Raw.dbo.wmslocation l

LEFT JOIN WH_Raw.dbo.inventlocation w
	ON l.dataareaid = w.dataareaid
		AND l.inventlocationid = w.inventlocationid

LEFT JOIN WH_Raw.dbo.inventsite s
	ON w.dataareaid = s.dataareaid
		AND w.inventsiteid = s.siteid

LEFT JOIN WH_Raw.dbo.whslocationprofile p
	ON l.dataareaid = p.dataareaid
		AND l.locprofileid = p.locprofileid

-- A row without a full key would duplicate LocationKey on later loads.
WHERE l.dataareaid IS NOT NULL
	AND l.inventlocationid IS NOT NULL
	AND l.wmslocationid IS NOT NULL

UNION ALL

SELECT -1 AS LocationKey
	,'Unknown' AS CMPNY
	,'Unknown' AS Warehouse_ID
	,'Unknown' AS Location_ID
	,'Unknown' AS LocationLabel
	,'Unknown' AS Warehouse_Name
	,'Unknown' AS Site_ID
	,'Unknown' AS Site_Name
	,NULL AS Zone_ID
	,NULL AS AdditionalZone1
	,NULL AS AdditionalZone2
	,NULL AS SortCode
	,NULL AS LocationProfile_ID
	,NULL AS LocationProfile_Name
	,NULL AS IsCycleCountable
	,NULL AS LocationFormat
	,NULL AS ProfileLocationType
	,NULL AS IsLicensePlateControlled
	,NULL AS D365_LastCountUTC
	,'D365FO' AS Source
	,NULL AS RecordEffectiveStartDate
	,NULL AS RecordEffectiveEndDate
	,NULL AS RecordStatus
GO
