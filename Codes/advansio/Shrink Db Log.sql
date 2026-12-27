
DBCC SQLPERF(LOGSPACE);

ALTER DATABASE GazetteFormFileResource SET RECOVERY SIMPLE;


USE GazetteFormFileResource;
DBCC SHRINKFILE (GazetteFormFileResource_Log, 20240);




USE master;
GO

DECLARE @dbname SYSNAME = N'GazetteFormFileResource';
DECLARE @logname SYSNAME;
DECLARE @logsizeMB INT;
DECLARE @usedPct DECIMAL(5,2);

-- Get log file logical name
SELECT @logname = name
FROM sys.master_files
WHERE database_id = DB_ID(@dbname)
  AND type_desc = 'LOG';

-- Check log usage
DBCC SQLPERF(LOGSPACE);

-- Capture usage for this database
SELECT @logsizeMB = size / 128,  -- pages to MB
       @usedPct = CAST(used_log_space_in_percent AS DECIMAL(5,2))
FROM sys.dm_db_log_space_usage
WHERE database_id = DB_ID(@dbname);

-- Decide shrink threshold
IF @logsizeMB > 20000 AND @usedPct < 10
BEGIN
    PRINT 'Shrinking log file...';
    USE [GazetteFormFileResource];
    DBCC SHRINKFILE (@logname, 10240); -- shrink to 10 GB
END
ELSE
BEGIN
    PRINT 'No shrink needed. Current size: ' + CAST(@logsizeMB AS VARCHAR) + ' MB, Used: ' + CAST(@usedPct AS VARCHAR) + '%';
END
GO