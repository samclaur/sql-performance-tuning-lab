-- =============================================
-- Performance Tuning Examples
-- Author: Samuel McLaurin
-- =============================================

USE InventoryDB;
GO

--  BEFORE: Slow query — no index, SELECT *
SELECT * FROM Orders
WHERE OrderDate > '2023-01-01';

--  AFTER: Optimized — specific columns + index
SELECT OrderID, ProductID, OrderDate, Quantity
FROM Orders
WHERE OrderDate > '2023-01-01';

-- Create index to support the query
CREATE NONCLUSTERED INDEX IX_Orders_OrderDate
ON Orders(OrderDate)
INCLUDE (OrderID, ProductID, Quantity);
GO

-- =============================================
-- Identifying Missing Indexes
-- =============================================
SELECT
    mig.index_group_handle,
    mid.index_handle,
    mid.statement AS TableName,
    mid.equality_columns,
    mid.inequality_columns,
    migs.avg_user_impact AS PercentImprovement
FROM sys.dm_db_missing_index_groups mig
JOIN sys.dm_db_missing_index_group_stats migs
    ON migs.group_handle = mig.index_group_handle
JOIN sys.dm_db_missing_index_details mid
    ON mig.index_handle = mid.index_handle
ORDER BY migs.avg_user_impact DESC;
GO

-- =============================================
-- Checking for Blocking Sessions
-- =============================================
SELECT
    blocking_session_id AS BlockingSession,
    session_id          AS BlockedSession,
    wait_type,
    wait_time / 1000    AS WaitSeconds,
    [text]              AS QueryText
FROM sys.dm_exec_requests
CROSS APPLY sys.dm_exec_sql_text(sql_handle)
WHERE blocking_session_id > 0;
GO
