-- ==============================================================================
-- Proje: NovaStore E-Ticaret Veri Yönetim Sistemi
-- ==============================================================================

-- BÖLÜM 1: Veri Tabanı Tasarımı (Logical Design ve DDL)
-- Veri taban var mi control et
USE master;
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'NovaStoreDB')
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- eger yoksa Yap

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(50),
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2)
);

CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT
);
GO

-- BÖLÜM 2: Veri Girişi (DML - Insert)
-- Görev 1: 5 adet Kategori ekleyin
INSERT INTO Categories (CategoryName) VALUES 
('Elektronik'), ('Giyim'), ('Kitap'), ('Kozmetik'), ('Ev ve Yaşam');

-- Görev 2: Her kategoriye ait en az 10-12 Ürün ekleyin
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES 
('Laptop', 25000.00, 15, 1), ('Akıllı Telefon', 15000.00, 50, 1), ('Kablosuz Kulaklık', 1200.00, 100, 1),
('Kışlık Mont', 1500.00, 10, 2), ('Spor Ayakkabı', 900.00, 25, 2),
('SQL Veri Tabanı Kitabı', 150.00, 40, 3), ('Python Programlama', 120.00, 5, 3),
('Parfüm', 800.00, 18, 4), ('Nemlendirici Krem', 300.00, 60, 4),
('Çalışma Masası', 2000.00, 8, 5), ('Masa Lambası', 250.00, 30, 5), ('Kahve Makinesi', 4500.00, 12, 5);

-- Görev 3: 5-6 adet Müşteri kaydı oluşturun
INSERT INTO Customers (FullName, City, Email) VALUES 
('Ahmet Yılmaz', 'İstanbul', 'ahmet.yilmaz@email.com'),
('Ayşe Kaya', 'Ankara', 'ayse.kaya@email.com'),
('Mehmet Demir', 'İzmir', 'mehmet.demir@email.com'),
('Fatma Çelik', 'Bursa', 'fatma.celik@email.com'),
('Ali Can', 'Antalya', 'ali.can@email.com');

-- Görev 4: 10 adet Sipariş ve Sipariş Detayları girin
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES 
(1, '2026-06-15 10:30:00', 26200.00), (2, '2026-06-16 14:20:00', 1500.00), 
(3, '2026-06-18 09:15:00', 4500.00), (4, '2026-06-20 16:45:00', 1100.00),
(5, '2026-06-21 11:00:00', 800.00), (1, '2026-06-21 12:00:00', 300.00),
(2, '2026-06-21 13:00:00', 250.00), (3, '2026-06-21 14:00:00', 2000.00),
(4, '2026-06-21 15:00:00', 120.00), (5, '2026-06-21 16:00:00', 4500.00);

INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES 
(1, 1, 1), (1, 3, 1), (2, 4, 1), (3, 12, 1), (4, 5, 1),
(5, 8, 1), (6, 9, 1), (7, 11, 1), (8, 10, 1), (9, 7, 1), (10, 12, 1);
GO

-- BÖLÜM 3: Sorgulama ve Analiz (DQL - Select ve Joins)
SELECT ProductName, Stock FROM Products WHERE Stock < 20 ORDER BY Stock DESC;

SELECT c.FullName, c.City, o.OrderDate, o.TotalAmount 
FROM Customers c INNER JOIN Orders o ON c.CustomerID = o.CustomerID;

SELECT p.ProductName, p.Price, cat.CategoryName 
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';

SELECT cat.CategoryName, COUNT(p.ProductID) AS UrunSayisi 
FROM Categories cat LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName;

SELECT c.FullName, SUM(o.TotalAmount) AS ToplamCiro 
FROM Customers c JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName ORDER BY ToplamCiro DESC;

SELECT OrderID, OrderDate, DATEDIFF(DAY, OrderDate, GETDATE()) AS GecenGunSayisi FROM Orders;
GO

-- BÖLÜM 4: İleri Seviye Veri Tabanı Nesneleri
CREATE VIEW vw_SiparisOzet AS
SELECT c.FullName, o.OrderDate, p.ProductName, od.Quantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID;
GO

BACKUP DATABASE NovaStoreDB TO DISK = 'C:\Yedek\NovaStoreDB.bak';
GO