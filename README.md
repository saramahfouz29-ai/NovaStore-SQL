# NovaStore E-Commerce Database Management System

**Author:** Sara Mahfouz  
**Date:** June 22, 2026

## Project Overview
NovaStore is a comprehensive relational database architecture designed for an e-commerce platform. This project demonstrates end-to-end database management, from logical design (DDL) and data insertion (DML) to complex querying (DQL) and advanced database objects.

## 1. Database Architecture (Logical Design)
The database (`NovaStoreDB`) consists of interconnected tables enforcing strict data integrity through Primary and Foreign Key constraints:
*   **Categories:** Product classifications.
*   **Products:** Inventory details, pricing, and stock levels.
*   **Customers:** Client profiles and contact information.
*   **Orders:** Transaction records and timestamps.
*   **OrderDetails:** Granular breakdown of individual order line items.

### Entity-Relationship (ER) Diagram
![NovaStore ER Diagram](ER_diagram.png)

## 2. Data Manipulation & Querying (DQL & Joins)
The system employs complex SQL queries to extract critical business intelligence. 

**Stock Analysis:**
```sql
SELECT ProductName, Stock FROM Products WHERE Stock < 20 ORDER BY Stock DESC;
```

**Customer Order Reporting (INNER JOIN):**
```sql
SELECT c.FullName, c.City, o.OrderDate, o.TotalAmount 
FROM Customers c INNER JOIN Orders o ON c.CustomerID = o.CustomerID;
```

**Revenue Generation by Customer (Aggregate & GROUP BY):**
```sql
SELECT c.FullName, SUM(o.TotalAmount) AS ToplamCiro 
FROM Customers c JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName ORDER BY ToplamCiro DESC;
```

## 3. Advanced Database Objects
To optimize data retrieval for recurring reports, the architecture includes custom `VIEW` structures.

**Order Summary View (`vw_SiparisOzet`):**
```sql
CREATE VIEW vw_SiparisOzet AS
SELECT c.FullName, o.OrderDate, p.ProductName, od.Quantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID;
```

## 4. Disaster Recovery
Structured backup procedures are configured to maintain data security:
```sql
BACKUP DATABASE NovaStoreDB TO DISK = 'C:\Yedek\NovaStoreDB.bak';
```
