CREATE OR ALTER VIEW [dbo].[vw_WorkOrder_ValidCountStatus]
AS
SELECT
     wt.[DATAAREAID]                         AS CMPNY
    ,wt.[WORKID]                             AS WorkId
    ,CAST(CASE
         WHEN wt.[WORKTRANSTYPE] = 15            THEN 'Not a count'
         WHEN wt.[WORKSTATUS] = 5                THEN 'Cancelled'
         WHEN ISNULL(wt.[WORKSTATUS], -1) <> 4   THEN 'Pending'
         WHEN rej.[WORKID] IS NOT NULL           THEN 'Invalid'
         ELSE 'Valid'
     END AS VARCHAR(20))                     AS ValidCountStatus

FROM [WH_Raw].[dbo].[WHSWORKTABLE] wt

-- One row per work order that has at least one Reject, so the join cannot repeat a work order
LEFT JOIN (
    SELECT wlcc.[DATAAREAID], wlcc.[WORKID]
    FROM [WH_Raw].[dbo].[WHSWORKLINECYCLECOUNT] wlcc
    WHERE wlcc.[ACCEPTREJECT] = 2
    GROUP BY wlcc.[DATAAREAID], wlcc.[WORKID]
) rej
    ON  rej.[DATAAREAID] = wt.[DATAAREAID]
    AND rej.[WORKID]     = wt.[WORKID]

WHERE wt.[WORKTRANSTYPE] IN (10,15)