BACKUP DATABASE [CompanyDB] 
TO DISK = N'C:\Backup\CompanyDB_20260417.bak'
WITH NOFORMAT, NOINIT, NAME = N'CompanyDB-Полная_резервная_копия', 
SKIP, NOREWIND, NOUNLOAD, STATS = 10;
GO