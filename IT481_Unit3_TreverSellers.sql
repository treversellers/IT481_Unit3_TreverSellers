IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'User_Sales')
BEGIN
    CREATE LOGIN [User_Sales] WITH PASSWORD = N'ChangeMe!Sales123';
    PRINT 'Created login: User_Sales';
END
ELSE
    PRINT 'Login User_Sales already exists';

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'User_HR')
BEGIN
    CREATE LOGIN [User_HR] WITH PASSWORD = N'ChangeMe!HR12345';
    PRINT 'Created login: User_HR';
END
ELSE
    PRINT 'Login User_HR already exists';

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'User_CEO')
BEGIN
    CREATE LOGIN [User_CEO] WITH PASSWORD = N'ChangeMe!CEO12345';
    PRINT 'Created login: User_CEO';
END
ELSE
    PRINT 'Login User_CEO already exists';
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'SalesRole' AND type = 'R')
BEGIN
    CREATE ROLE [SalesRole];
    PRINT 'Created DB role: SalesRole';
END
ELSE
    PRINT 'DB role SalesRole already exists';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'HRRole' AND type = 'R')
BEGIN
    CREATE ROLE [HRRole];
    PRINT 'Created DB role: HRRole';
END
ELSE
    PRINT 'DB role HRRole already exists';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'CEORole' AND type = 'R')
BEGIN
    CREATE ROLE [CEORole];
    PRINT 'Created DB role: CEORole';
END
ELSE
    PRINT 'DB role CEORole already exists';
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'User_Sales')
BEGIN
    CREATE USER [User_Sales] FOR LOGIN [User_Sales];
    PRINT 'Created DB user: User_Sales';
END
ELSE
    PRINT 'DB user User_Sales already exists';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'User_HR')
BEGIN
    CREATE USER [User_HR] FOR LOGIN [User_HR];
    PRINT 'Created DB user: User_HR';
END
ELSE
    PRINT 'DB user User_HR already exists';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'User_CEO')
BEGIN
    CREATE USER [User_CEO] FOR LOGIN [User_CEO];
    PRINT 'Created DB user: User_CEO';
END
ELSE
    PRINT 'DB user User_CEO already exists';
GO

GRANT SELECT ON dbo.Orders TO [SalesRole];
GRANT SELECT ON dbo.Customers TO [SalesRole];
GRANT SELECT ON dbo.Employees TO [HRRole];
GRANT SELECT ON dbo.Orders TO [CEORole];
GRANT SELECT ON dbo.Customers TO [CEORole];
GRANT SELECT ON dbo.Employees TO [CEORole];
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members rm
    JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
    JOIN sys.database_principals u ON rm.member_principal_id = u.principal_id
    WHERE r.name = N'SalesRole' AND u.name = N'User_Sales'
)
BEGIN
    ALTER ROLE [SalesRole] ADD MEMBER [User_Sales];
    PRINT 'Added User_Sales to SalesRole';
END
ELSE
    PRINT 'User_Sales is already a member of SalesRole';
IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members rm
    JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
    JOIN sys.database_principals u ON rm.member_principal_id = u.principal_id
    WHERE r.name = N'HRRole' AND u.name = N'User_HR'
)
BEGIN
    ALTER ROLE [HRRole] ADD MEMBER [User_HR];
    PRINT 'Added User_HR to HRRole';
END
ELSE
    PRINT 'User_HR is already a member of HRRole';
    IF NOT EXISTS (
    SELECT 1 FROM sys.database_role_members rm
    JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
    JOIN sys.database_principals u ON rm.member_principal_id = u.principal_id
    WHERE r.name = N'CEORole' AND u.name = N'User_CEO'
)
BEGIN
    ALTER ROLE [CEORole] ADD MEMBER [User_CEO];
    PRINT 'Added User_CEO to CEORole';
END
ELSE
    PRINT 'User_CEO is already a member of CEORole';
GO

PRINT '=== Effective SELECT permissions check (showing grant lines) ===';
SELECT
    dp.name AS PrincipalName,
    o.name AS ObjectName,
    perm.permission_name,
    perm.state_desc
FROM sys.database_permissions perm
LEFT JOIN sys.objects o ON perm.major_id = o.object_id
LEFT JOIN sys.database_principals dp ON perm.grantee_principal_id = dp.principal_id
WHERE perm.permission_name = 'SELECT'
AND o.name IN ('Orders','Customers','Employees')
ORDER BY dp.name, o.name;
GO