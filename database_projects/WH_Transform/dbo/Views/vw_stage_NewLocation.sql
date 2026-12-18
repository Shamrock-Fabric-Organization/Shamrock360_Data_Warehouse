CREATE OR ALTER VIEW [dbo].[vw_stage_NewLocation]
AS
SELECT
	 Source.LocationKey
	,Source.CMPNY
	,Source.Warehouse_ID
	,Source.Location_ID
	,Source.LocationLabel
	,Source.Warehouse_Name
	,Source.Site_ID
	,Source.Site_Name
	,Source.Zone_ID
	,Source.AdditionalZone1
	,Source.AdditionalZone2
	,Source.SortCode
	,Source.LocationProfile_ID
	,Source.LocationProfile_Name
	,Source.IsCycleCountable
	,Source.LocationFormat
	,Source.ProfileLocationType
	,Source.IsLicensePlateControlled
	,Source.D365_LastCountUTC
	,Source.Source
	,CAST('1900-01-01' AS DATETIME2(3)) AS RecordEffectiveStartDate
	,CAST('2099-12-31 00:00:01.000' AS DATETIME2(3)) AS RecordEffectiveEndDate
	,1 AS RecordStatus

FROM [dbo].[vw_stage_DIM_Location_incoming] AS Source
WHERE NOT EXISTS (
		SELECT 1
		FROM [dbo].[tbl_DIM_Location] AS Target
		WHERE Target.CMPNY = Source.CMPNY
			AND Target.Warehouse_ID = Source.Warehouse_ID
			AND Target.Location_ID = Source.Location_ID
			AND Target.RecordStatus = 1
		);
GO
