IF DB_ID('mssql_test') IS NULL
    CREATE DATABASE mssql_test;
GO

USE mssql_test;
GO

IF OBJECT_ID('dbo.employees', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.employees (
        id INT IDENTITY(1,1) PRIMARY KEY,
        name VARCHAR(100),
        department VARCHAR(100)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.employees)
BEGIN
    INSERT INTO dbo.employees (name, department)
    VALUES ('John', 'IT'), ('Mary', 'HR');
END
GO
