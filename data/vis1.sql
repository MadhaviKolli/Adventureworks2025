
USE AdventureWorks2025;
GO

select * from Sales.SalesOrderHeader
select * from Production.Product
select * from Production.ProductCategory
select * from Production.ProductSubcategory


SELECT
    COALESCE(pc.Name, 'Uncategorized') AS MainCategory,
    ROUND(SUM(sod.LineTotal), 2) AS TotalSales
FROM Sales.SalesOrderDetail AS sod
LEFT JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID
LEFT JOIN Production.ProductSubcategory AS psc
    ON p.ProductSubcategoryID = psc.ProductSubcategoryID
LEFT JOIN Production.ProductCategory AS pc
    ON psc.ProductCategoryID = pc.ProductCategoryID
GROUP BY COALESCE(pc.Name, 'Uncategorized')
ORDER BY TotalSales DESC;


SELECT
    YEAR(soh.OrderDate) AS SalesYear,
    MONTH(soh.OrderDate) AS SalesMonth,
    SUM(sod.LineTotal) AS TotalSales
FROM Sales.SalesOrderDetail AS sod
LEFT JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID
GROUP BY YEAR(soh.OrderDate), MONTH(soh.OrderDate)
ORDER BY SalesYear, SalesMonth;


SELECT 
    MIN(soh.OrderDate) AS FirstOrderDate,
    MAX(soh.OrderDate) AS LastOrderDate
FROM Sales.SalesOrderHeader AS soh
JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID;    



SELECT
    soh.TerritoryID AS TerritoryID,
    COALESCE(st.Name,'Unassigned region') AS RegionName,
    SUM(sod.LineTotal) AS TotalSales,
    COUNT(DISTINCT soh.CustomerID) AS UniqueCustomers
FROM Sales.SalesOrderDetail AS sod
LEFT JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID
LEFT JOIN Sales.SalesTerritory AS st
    ON soh.TerritoryID = st.TerritoryID
GROUP BY soh.TerritoryID, COALESCE(st.Name,'Unassigned region')
ORDER BY TotalSales DESC;        



DECLARE @TerritoryID int = NULL;

SELECT
    COUNT(*) AS NumberOfOrderLines,
    COUNT(DISTINCT soh.CustomerID) AS UniqueCustomers
FROM Sales.SalesOrderDetail AS sod
LEFT JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID
WHERE (@TerritoryID IS NULL OR soh.TerritoryID = @TerritoryID);


--- For VG Assignment -----
--- For VG Assignment -----
---Creating a category sales report ----
DECLARE @StartDate date = '2011-01-01';
DECLARE @EndDate date = '2015-01-01';

SELECT
        pc.ProductCategoryID AS CategoryID,
        pc.Name AS Category,
        SUM(sod.LineTotal) AS SalesAmount

    FROM Sales.SalesOrderDetail sod

    JOIN Sales.SalesOrderHeader soh
        ON sod.SalesOrderID = soh.SalesOrderID

    JOIN Production.Product p
        ON sod.ProductID = p.ProductID

    JOIN Production.ProductSubcategory ps
        ON p.ProductSubcategoryID =
           ps.ProductSubcategoryID

    JOIN Production.ProductCategory pc
        ON ps.ProductCategoryID =
           pc.ProductCategoryID

        WHERE soh.OrderDate >= @StartDate
            AND soh.OrderDate < @EndDate

    GROUP BY
        pc.ProductCategoryID,
        pc.Name

    ORDER BY pc.Name

---- find dates with sales ------

SELECT DISTINCT
    DATEFROMPARTS(
        YEAR(soh.OrderDate),
        MONTH(soh.OrderDate),
        1
    ) AS SalesMonth

FROM Sales.SalesOrderHeader soh

JOIN Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID

JOIN Production.Product p
    ON sod.ProductID = p.ProductID

JOIN Production.ProductSubcategory ps
    ON p.ProductSubcategoryID =
       ps.ProductSubcategoryID

JOIN Production.ProductCategory pc
    ON ps.ProductCategoryID =
       pc.ProductCategoryID

ORDER BY SalesMonth


---- Verify that the sum of all sales in the category report matches the total sales in the source data ----

DECLARE @StartDate date = '2011-01-01';
DECLARE @EndDate date = '2015-01-01';

SELECT
        COALESCE(
            SUM(sod.LineTotal),
            0
        ) AS TotalSales

    FROM Sales.SalesOrderHeader soh

    JOIN Sales.SalesOrderDetail sod
        ON soh.SalesOrderID = sod.SalesOrderID

    JOIN Production.Product p
        ON sod.ProductID = p.ProductID

    JOIN Production.ProductSubcategory ps
        ON p.ProductSubcategoryID =
           ps.ProductSubcategoryID

    JOIN Production.ProductCategory pc
        ON ps.ProductCategoryID =
           pc.ProductCategoryID

    WHERE soh.OrderDate >= @StartDate
      AND soh.OrderDate < @EndDate