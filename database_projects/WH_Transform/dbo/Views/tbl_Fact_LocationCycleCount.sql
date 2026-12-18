
/*=============================================================================
  D365 F&O - Count history by location

  Purpose : One row per counting work order (WORKTRANSTYPE = 10), all statuses.
            Last valid count date and number of valid counts per location are
            measures on this fact, started from tbl_DIM_Location so locations
            that were never counted stay in the result.

  Notes   :
    - Status and dates come from the work header, never from the work line.
    - ValidCountStatus comes from vw_WorkOrder_ValidCountStatus, the same view
      the work order dimension reads.
    - ClosedUTC is the header value as D365 holds it. Counts in pending review
      already carry a closed date, so ClosedDateKey, MinutesToCount and
      DaysCreatedToClosed are filled only when the header status is 4 (Closed).
    - Blank D365 dates are 1900-01-01. Their date key is 19000101, the same as
      tbl_Fact_WorkOrderCycleCountTransactions, and they give no duration (NULL).
    - Dates are UTC. DaysCreatedToClosed counts UTC calendar days.
    - HasNoTransactions is 1 on any count without transactions, open ones too.
    - No quantities. They are on the item level fact.
    - A key is -1 when the dimension has no current row.
=============================================================================*/

CREATE OR ALTER VIEW [dbo].[tbl_Fact_LocationCycleCount]
AS
WITH CountHeader AS (
    SELECT
         wt.[DATAAREAID]                     AS CMPNY
        ,wt.[WORKID]                         AS WorkId
        ,wt.[INVENTLOCATIONID]               AS Warehouse_ID
        ,wt.[INVENTSITEID]                   AS Site_ID
        ,wt.[WORKSTATUS_$label]              AS WorkStatus
        ,wt.[CREATEDDATETIME]                AS CreatedUTC
        ,wt.[WORKINPROCESSUTCDATETIME]       AS StartedUTC
        ,wt.[WORKCLOSEDUTCDATETIME]          AS ClosedUTC
        ,wt.[WORKCANCELLEDUTCDATETIME]       AS CancelledUTC
        ,wt.[WORKCREATEDBY]                  AS CreatedByUser
        ,wt.[WORKCANCELLEDBYUSER]            AS CancelledByUser
        ,CASE WHEN wt.[CYCLECOUNTPLANOVERVIEW] <> 0 THEN 1 ELSE 0 END AS IsFromCountPlan
        -- NULL when blank, so a blank date cannot produce a duration
        ,CASE WHEN wt.[CREATEDDATETIME] > '1900-01-02' THEN wt.[CREATEDDATETIME] END AS RealCreatedUTC
        ,CASE WHEN wt.[WORKINPROCESSUTCDATETIME] > '1900-01-02' THEN wt.[WORKINPROCESSUTCDATETIME] END AS RealStartedUTC
        ,CASE WHEN wt.[WORKSTATUS] = 4 AND wt.[WORKCLOSEDUTCDATETIME] > '1900-01-02' THEN wt.[WORKCLOSEDUTCDATETIME] END AS FinalClosedUTC
    FROM [WH_Raw].[dbo].[WHSWORKTABLE] wt
    WHERE wt.[WORKTRANSTYPE] = 10   -- CycleCount work orders only
),

-- The counted location and the user are on the work line with a blank item. Every count has exactly one such line today.
-- If a count ever has several, one is picked so the fact keeps one row per count: a line with a location first,
-- then the lowest line number, then the lowest RECID.
CountLine AS (
    SELECT r.CMPNY, r.WorkId, r.Location_ID, r.CountedByUser
    FROM (
        SELECT
             wl.[DATAAREAID]                 AS CMPNY
            ,wl.[WORKID]                     AS WorkId
            ,wl.[WMSLOCATIONID]              AS Location_ID
            ,wl.[USERID]                     AS CountedByUser
            ,ROW_NUMBER() OVER (
                PARTITION BY wl.[DATAAREAID], wl.[WORKID]
                ORDER BY CASE WHEN wl.[WMSLOCATIONID] IS NULL OR wl.[WMSLOCATIONID] = '' THEN 1 ELSE 0 END
                        ,wl.[LINENUM]
                        ,wl.[RECID]
             )                               AS rn
        FROM [WH_Raw].[dbo].[WHSWORKLINE] wl
        JOIN CountHeader ch
            ON  ch.CMPNY  = wl.[DATAAREAID]
            AND ch.WorkId = wl.[WORKID]
        WHERE wl.[ITEMID] IS NULL OR wl.[ITEMID] = ''
    ) r
    WHERE r.rn = 1
),

-- Cycle count transactions summarized to one row per work order before the join
CountTransactions AS (
    SELECT
         wlcc.[DATAAREAID]                   AS CMPNY
        ,wlcc.[WORKID]                       AS WorkId
        ,COUNT(*)                            AS TransactionRows
        ,SUM(CASE WHEN wlcc.[ACCEPTREJECT] = 1 THEN 1 ELSE 0 END) AS AcceptedRows
        ,SUM(CASE WHEN wlcc.[ACCEPTREJECT] = 2 THEN 1 ELSE 0 END) AS RejectedRows
        ,SUM(CASE WHEN wlcc.[ACCEPTREJECT] = 0 THEN 1 ELSE 0 END) AS UndecidedRows
        ,COUNT(DISTINCT CASE WHEN wlcc.[ITEMID] <> '' THEN wlcc.[ITEMID] END) AS DistinctItems
        ,SUM(CASE WHEN wlcc.[QTYCOUNTED] <> wlcc.[QTYEXPECTED] THEN 1 ELSE 0 END) AS RowsWithVariance
        -- Number of different adjustment work orders created from the count
        ,COUNT(DISTINCT CASE WHEN wlcc.[ADJUSTMENTWORKID] <> '' THEN wlcc.[ADJUSTMENTWORKID] END) AS AdjustmentCount
    FROM [WH_Raw].[dbo].[WHSWORKLINECYCLECOUNT] wlcc
    GROUP BY wlcc.[DATAAREAID], wlcc.[WORKID]
)

SELECT
     h.CMPNY                                                                                      AS CMPNY
    ,h.WorkId                                                                                     AS WorkId
    ,ISNULL(dl.LocationKey, -1)                                                                   AS LocationKey
    ,ISNULL(dwo.WorkOrderKey, -1)                                                                 AS WorkOrderKey
    ,ISNULL(dw.WarehouseKey, -1)                                                                  AS WarehouseKey
    ,ISNULL(ds.SiteKey, -1)                                                                       AS SiteKey
    ,ISNULL(dle.Legal_EntityKey, -1)                                                              AS Legal_EntityKey
    ,ISNULL(CONVERT(INT, CONVERT(CHAR(8), h.FinalClosedUTC, 112)), 19000101)                      AS ClosedDateKey
    ,ISNULL(CONVERT(INT, CONVERT(CHAR(8), h.CreatedUTC, 112)), 19000101)                          AS CreatedDateKey
    ,ISNULL(CONVERT(INT, CONVERT(CHAR(8), h.StartedUTC, 112)), 19000101)                          AS StartedDateKey
    ,ISNULL(CONVERT(INT, CONVERT(CHAR(8), h.CancelledUTC, 112)), 19000101)                        AS CancelledDateKey
    ,vcs.ValidCountStatus                                                                         AS ValidCountStatus
    ,CASE WHEN vcs.ValidCountStatus = 'Valid' THEN 1 ELSE 0 END                                   AS IsValidCount
    ,CASE WHEN tx.WorkId IS NULL THEN 1 ELSE 0 END                                                AS HasNoTransactions
    ,h.WorkStatus                                                                                 AS WorkStatus
    ,h.CreatedUTC                                                                                 AS CreatedUTC
    ,h.StartedUTC                                                                                 AS StartedUTC
    ,h.ClosedUTC                                                                                  AS ClosedUTC
    ,h.CancelledUTC                                                                               AS CancelledUTC
    ,CAST(DATEDIFF(SECOND, h.RealStartedUTC, h.FinalClosedUTC) / 60.0 AS DECIMAL(18,2))           AS MinutesToCount
    ,DATEDIFF(DAY, h.RealCreatedUTC, h.FinalClosedUTC)                                            AS DaysCreatedToClosed
    ,ISNULL(tx.TransactionRows, 0)                                                                AS TransactionRows
    ,ISNULL(tx.AcceptedRows, 0)                                                                   AS AcceptedRows
    ,ISNULL(tx.RejectedRows, 0)                                                                   AS RejectedRows
    ,ISNULL(tx.UndecidedRows, 0)                                                                  AS UndecidedRows
    ,ISNULL(tx.DistinctItems, 0)                                                                  AS DistinctItems
    ,ISNULL(tx.RowsWithVariance, 0)                                                               AS RowsWithVariance
    ,ISNULL(tx.AdjustmentCount, 0)                                                                AS AdjustmentCount
    ,cl.CountedByUser                                                                             AS CountedByUser
    ,h.CreatedByUser                                                                              AS CreatedByUser
    ,h.CancelledByUser                                                                            AS CancelledByUser
    ,h.IsFromCountPlan                                                                            AS IsFromCountPlan

FROM CountHeader h

LEFT JOIN WH_Transform.dbo.vw_WorkOrder_ValidCountStatus vcs
    ON  h.CMPNY  = vcs.CMPNY
    AND h.WorkId = vcs.WorkId

LEFT JOIN CountLine cl
    ON  h.CMPNY  = cl.CMPNY
    AND h.WorkId = cl.WorkId

LEFT JOIN CountTransactions tx
    ON  h.CMPNY  = tx.CMPNY
    AND h.WorkId = tx.WorkId

LEFT JOIN WH_Transform.dbo.tbl_DIM_Location dl
    ON  h.CMPNY        = dl.CMPNY
    AND h.Warehouse_ID = dl.Warehouse_ID
    AND cl.Location_ID = dl.Location_ID
    AND dl.RecordStatus = 1

LEFT JOIN WH_Transform.dbo.tbl_DIM_WorkOrder dwo
    ON  h.WorkId = dwo.WorkId
    AND h.CMPNY  = dwo.CMPNY
    AND dwo.RecordStatus = 1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Warehouse dw
    ON  h.CMPNY        = dw.CMPNY
    AND h.Warehouse_ID = dw.Warehouse_ID
    AND dw.RecordStatus = 1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Site ds
    ON  h.Site_ID = ds.Site_ID
    AND h.CMPNY   = ds.CMPNY
    AND ds.RecordStatus = 1

LEFT JOIN WH_Transform.dbo.tbl_DIM_Legal_Entity dle
    ON  h.CMPNY = dle.CMPNY
    AND dle.RecordStatus = 1
GO
