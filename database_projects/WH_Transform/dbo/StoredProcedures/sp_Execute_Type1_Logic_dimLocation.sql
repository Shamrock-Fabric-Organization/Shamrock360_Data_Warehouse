CREATE OR ALTER PROCEDURE [dbo].[sp_Execute_Type1_Logic_dimLocation]
AS
BEGIN
	-- Drop intermediate objects if they exist
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_New;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Deleted;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Final;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Type1_UpdatesNeeded;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Type1_OnlyUpdatedRecords;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Append;

	-- Step 1: Identify new records not in the current dimension table
	CREATE TABLE stage_tbl_DIM_Location_New AS
	SELECT *
	FROM vw_stage_NewLocation;

	-- Step 2: Not used (Type 1 only, no records are expired because of a change)

	-- Step 3: Identify records with Type 1-only changes
	-- The two flag columns compare NULL as -1, so a change between no profile (NULL) and 0 is picked up
	CREATE TABLE stage_tbl_DIM_Location_Type1_UpdatesNeeded AS
	SELECT Target.*
	FROM tbl_DIM_Location AS Target
	JOIN vw_stage_DIM_Location_incoming AS Source
		ON Target.CMPNY = Source.CMPNY
			AND Target.Warehouse_ID = Source.Warehouse_ID
			AND Target.Location_ID = Source.Location_ID
	WHERE Target.RecordStatus = 1
		AND (
			ISNULL(Target.LocationLabel, '') <> ISNULL(Source.LocationLabel, '')
			OR ISNULL(Target.Warehouse_Name, '') <> ISNULL(Source.Warehouse_Name, '')
			OR ISNULL(Target.Site_ID, '') <> ISNULL(Source.Site_ID, '')
			OR ISNULL(Target.Site_Name, '') <> ISNULL(Source.Site_Name, '')
			OR ISNULL(Target.Zone_ID, '') <> ISNULL(Source.Zone_ID, '')
			OR ISNULL(Target.AdditionalZone1, '') <> ISNULL(Source.AdditionalZone1, '')
			OR ISNULL(Target.AdditionalZone2, '') <> ISNULL(Source.AdditionalZone2, '')
			OR ISNULL(Target.SortCode, 0) <> ISNULL(Source.SortCode, 0)
			OR ISNULL(Target.LocationProfile_ID, '') <> ISNULL(Source.LocationProfile_ID, '')
			OR ISNULL(Target.LocationProfile_Name, '') <> ISNULL(Source.LocationProfile_Name, '')
			OR ISNULL(Target.IsCycleCountable, -1) <> ISNULL(Source.IsCycleCountable, -1)
			OR ISNULL(Target.LocationFormat, '') <> ISNULL(Source.LocationFormat, '')
			OR ISNULL(Target.ProfileLocationType, '') <> ISNULL(Source.ProfileLocationType, '')
			OR ISNULL(Target.IsLicensePlateControlled, -1) <> ISNULL(Source.IsLicensePlateControlled, -1)
			OR ISNULL(Target.D365_LastCountUTC, '1900-01-01') <> ISNULL(Source.D365_LastCountUTC, '1900-01-01')
			);

	-- Create table with Type 1 changes for insert into final table
	CREATE TABLE stage_tbl_DIM_Location_Type1_OnlyUpdatedRecords AS
	SELECT
		 Target.LocationKey
		,Target.CMPNY
		,Target.Warehouse_ID
		,Target.Location_ID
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
		,Target.Source
		,Target.RecordEffectiveStartDate
		,Target.RecordEffectiveEndDate
		,Target.RecordStatus
	FROM stage_tbl_DIM_Location_Type1_UpdatesNeeded AS Target
	JOIN vw_stage_DIM_Location_incoming AS Source
		ON Target.CMPNY = Source.CMPNY
			AND Target.Warehouse_ID = Source.Warehouse_ID
			AND Target.Location_ID = Source.Location_ID;

	-- Step 4: Identify records deleted from source
	CREATE TABLE stage_tbl_DIM_Location_Deleted AS
	SELECT *
	FROM tbl_DIM_Location AS Target
	WHERE Target.RecordStatus = 1
		AND NOT EXISTS (
			SELECT 1
			FROM vw_stage_DIM_Location_incoming AS Source
			WHERE Target.CMPNY = Source.CMPNY
				AND Target.Warehouse_ID = Source.Warehouse_ID
				AND Target.Location_ID = Source.Location_ID
			);

	-- Step 5: Build the final dimension combining unchanged, new, updated and deleted records
	CREATE TABLE stage_tbl_DIM_Location_Final AS

	-- Unchanged active records
	SELECT *
	FROM tbl_DIM_Location
	WHERE RecordStatus = 1
		AND (ISNULL(CMPNY, '') + '~=~' + ISNULL(Warehouse_ID, '') + '~=~' + ISNULL(Location_ID, '')) NOT IN (
			SELECT ISNULL(CMPNY, '') + '~=~' + ISNULL(Warehouse_ID, '') + '~=~' + ISNULL(Location_ID, '')
			FROM stage_tbl_DIM_Location_Deleted
			UNION
			SELECT ISNULL(CMPNY, '') + '~=~' + ISNULL(Warehouse_ID, '') + '~=~' + ISNULL(Location_ID, '')
			FROM stage_tbl_DIM_Location_Type1_UpdatesNeeded
			)

	UNION ALL

	-- New records
	SELECT *
	FROM stage_tbl_DIM_Location_New

	UNION ALL

	-- Type 1 updated records
	SELECT *
	FROM stage_tbl_DIM_Location_Type1_OnlyUpdatedRecords

	UNION ALL

	-- Deleted records (set RecordStatus = 0)
	SELECT
		 LocationKey
		,CMPNY
		,Warehouse_ID
		,Location_ID
		,LocationLabel
		,Warehouse_Name
		,Site_ID
		,Site_Name
		,Zone_ID
		,AdditionalZone1
		,AdditionalZone2
		,SortCode
		,LocationProfile_ID
		,LocationProfile_Name
		,IsCycleCountable
		,LocationFormat
		,ProfileLocationType
		,IsLicensePlateControlled
		,D365_LastCountUTC
		,Source
		,RecordEffectiveStartDate
		,GETDATE() AS RecordEffectiveEndDate
		,0 AS RecordStatus
	FROM stage_tbl_DIM_Location_Deleted;

	-- Step 6: Build deduplicated append table
	CREATE TABLE stage_tbl_DIM_Location_Append AS
	SELECT *
	FROM tbl_DIM_Location f
	WHERE NOT EXISTS (
			SELECT 1
			FROM stage_tbl_DIM_Location_Final AS d
			WHERE d.CMPNY = f.CMPNY
				AND d.Warehouse_ID = f.Warehouse_ID
				AND d.Location_ID = f.Location_ID
				AND d.RecordEffectiveStartDate = f.RecordEffectiveStartDate
			)

	UNION ALL

	SELECT *
	FROM stage_tbl_DIM_Location_Final
	ORDER BY CMPNY
		,Warehouse_ID
		,Location_ID
		,RecordEffectiveStartDate;

	-- Step 7: Replace dimension table
	BEGIN TRY
	BEGIN TRAN;

	DROP TABLE IF EXISTS tbl_DIM_Location;

	CREATE TABLE tbl_DIM_Location AS
	SELECT *
	FROM stage_tbl_DIM_Location_Append;

	COMMIT TRAN;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRAN;
		THROW;
	END CATCH

	-- Step 8: Clean up staging tables
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_New;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Deleted;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Final;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Type1_UpdatesNeeded;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Type1_OnlyUpdatedRecords;
	DROP TABLE IF EXISTS stage_tbl_DIM_Location_Append;

END;
GO
