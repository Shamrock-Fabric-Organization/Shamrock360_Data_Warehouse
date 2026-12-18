--use WH_Transform

CREATE OR ALTER     VIEW [dbo].[vw_stage_DIM_WorkOrder_incoming]
AS
SELECT
    ABS(CAST(CAST(
    HASHBYTES('SHA2_256',
        CONCAT(
             CAST(NEWID()       AS VARCHAR(36)), '|'
            ,CAST(SYSDATETIME() AS VARCHAR(30)), '|'
            ,CAST(NEWID()       AS VARCHAR(36)), '|'
            ,CAST(wt.[WORKID]   AS VARCHAR(100))
        )
    ) AS BINARY(8)) AS BIGINT))              AS WorkOrderKey

    ,wt.[DATAAREAID]                         AS CMPNY
    ,wt.[WORKID]                             AS WorkId
    ,wt.[WORKCANCELLEDUTCDATETIME]           AS WorkCancelledUTC
    ,wt.[WORKINPROCESSUTCDATETIME]           AS WorkStartedUTC
    ,wt.[WORKCLOSEDUTCDATETIME]              AS WorkClosedUTC
    ,wt.[CREATEDDATETIME]                    AS CreatedDateTime
    ,wt.[MODIFIEDDATETIME]                   AS ModifiedDateTime
    ,wt.[WORKSTATUS_$label]                  AS CountWorkStatus
    ,wt.[WORKCREATEDBY]                      AS WorkCreatedBy
    ,wt.[ISPARTIALCYCLECOUNTWORK_$label]     AS IsPartialCount
    ,wt.[worktranstype_$label]               AS WorkTransType
    ,wt.[WORKPRIORITY]                       AS WorkPriority
    ,vcs.[ValidCountStatus]                  AS ValidCountStatus   -- rule is in vw_WorkOrder_ValidCountStatus

    ,'D365FO'                                AS Source
    ,CONVERT(datetime2(3), NULL)             AS RecordEffectiveStartDate
    ,CONVERT(datetime2(3), NULL)             AS RecordEffectiveEndDate
    ,CONVERT(int, NULL)                      AS RecordStatus

FROM [WH_Raw].[dbo].[WHSWORKTABLE] wt

LEFT JOIN [WH_Transform].[dbo].[vw_WorkOrder_ValidCountStatus] vcs
    ON  vcs.[CMPNY]  = wt.[DATAAREAID]
    AND vcs.[WorkId] = wt.[WORKID]

WHERE wt.[WORKTRANSTYPE] in (10,15)   -- CycleCount work orders and Adjustments only

UNION ALL

SELECT
     -1                                      AS WorkOrderKey
    ,'Unknown'                               AS CMPNY
    ,'Unknown'                               AS WorkId
    ,NULL                                    AS WorkCancelledUTC
    ,NULL                                    AS WorkStartedUTC
    ,NULL                                    AS WorkClosedUTC
    ,NULL                                    AS CreatedDateTime
    ,NULL                                    AS ModifiedDateTime
    ,NULL                                    AS CountWorkStatus
    ,NULL                                    AS WorkCreatedBy
    ,NULL                                    AS IsPartialCount
    ,NULL                                    AS WorkTransType
    ,NULL                                    AS WorkPriority
    ,NULL                                    AS ValidCountStatus
    ,'D365FO'                                AS Source
    ,NULL                                    AS RecordEffectiveStartDate
    ,NULL                                    AS RecordEffectiveEndDate
    ,NULL                                    AS RecordStatus
GO


