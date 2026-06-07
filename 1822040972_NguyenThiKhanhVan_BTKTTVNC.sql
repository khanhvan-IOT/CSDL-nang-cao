
--BÀI TẬP CÁC KỸ THUẬT TRUY VẤN NÂNG CAO--Nguyễn Thị Khánh Vân
--Câu 1 – CASE WHEN--

--Phân loại đơn hàng theo Freight--

SELECT OrderID, Freight,
       CASE 
           WHEN Freight >= 50 THEN N'Cao'
           ELSE N'Thấp'
       END AS PhanLoai
FROM Orders;

--Câu 2 – CASE WHEN--

--Xác định có hay không phí vận chuyển--

SELECT OrderID,
       CASE
           WHEN Freight IS NULL OR Freight = 0 THEN N'Không có'
           ELSE N'Có'
       END AS PhiVanChuyen
FROM Orders;

--Câu 3 – CASE WHEN--

--Kiểm tra khách hàng có đơn hàng hay chưa--

SELECT CustomerID,
       CASE
           WHEN CustomerID IN (SELECT CustomerID FROM Orders)
           THEN N'Có đơn hàng'
           ELSE N'Chưa có đơn hàng'
       END AS TrangThai
FROM Customers;

--Câu 4 – CASE WHEN--

--Nhân viên có phải là quản lý hay không--

SELECT EmployeeID,
       CASE
           WHEN ReportsTo IS NULL THEN N'Quản lý'
           ELSE N'Nhân viên'
       END AS VaiTro
FROM Employees;

--Câu 5 – CASE WHEN--

--So sánh Freight với trung bình--

SELECT OrderID,
       CASE
           WHEN Freight > (SELECT AVG(Freight) FROM Orders)
           THEN N'Cao hơn TB'
           ELSE N'Thấp hơn TB'
       END AS DanhGia
FROM Orders;

--Câu 6 – CASE WHEN--

--Phân loại nhân viên theo năm làm việc--

SELECT EmployeeID,
       CASE
           WHEN DATEDIFF(YEAR, HireDate, GETDATE()) < 5 THEN N'Mới'
           WHEN DATEDIFF(YEAR, HireDate, GETDATE()) < 10 THEN N'Có kinh nghiệm'
           ELSE N'Lâu năm'
       END AS ThamNien
FROM Employees;

--Câu 7 – CASE WHEN--

--Phân loại sản phẩm theo đơn giá--

SELECT ProductID,
       CASE
           WHEN UnitPrice < 20 THEN N'Rẻ'
           WHEN UnitPrice < 50 THEN N'Trung bình'
           ELSE N'Đắt'
       END AS Gia
FROM Products;

--Câu 8 – CASE WHEN--

--Phân loại đơn hàng theo số lượng sản phẩm--

SELECT O.OrderID,
       CASE
           WHEN COUNT(OD.ProductID) < 3 THEN N'Ít'
           ELSE N'Nhiều'
       END AS SoLuong
FROM Orders O
JOIN [Order Details] OD ON O.OrderID = OD.OrderID
GROUP BY O.OrderID;

--Câu 9 – IF (Stored Procedure / Script)--

--Đánh giá khách hàng theo tổng tiền mua--

DECLARE @TongTien money;

SELECT @TongTien = SUM(OD.UnitPrice * OD.Quantity)
FROM Orders O
JOIN [Order Details] OD ON O.OrderID = OD.OrderID
WHERE O.CustomerID = 'ALFKI';

IF @TongTien < 10000
    PRINT N'Khách thường';
ELSE IF @TongTien < 50000
    PRINT N'Khách tiềm năng';
ELSE
    PRINT N'Khách VIP';

-- Câu 10. Dùng WITH, tính giá trị trung bình của Freight--
--Tính Freight trung bình của tất cả đơn hàng bằng CTE--
WITH AvgFreight AS (
    SELECT AVG(Freight) AS FreightTB
    FROM Orders
)
SELECT FreightTB
FROM AvgFreight;

-- Câu 11: Sản phẩm có giá > trung bình--
WITH AvgPrice AS (
    SELECT AVG(UnitPrice) AS GiaTB
    FROM Products
)
SELECT P.ProductID, P.ProductName, P.UnitPrice
FROM Products P
JOIN AvgPrice A ON P.UnitPrice > A.GiaTB;


-- Câu 12: Khách hàng có số đơn > trung bình
WITH OrderCount AS (
    SELECT CustomerID, COUNT(*) AS SoDon
    FROM Orders
    GROUP BY CustomerID
),
AvgOrder AS (
    SELECT AVG(SoDon) AS SoDonTB
    FROM OrderCount
)
SELECT C.CustomerID, C.CompanyName, O.SoDon
FROM OrderCount O
JOIN AvgOrder A ON O.SoDon > A.SoDonTB
JOIN Customers C ON O.CustomerID = C.CustomerID;




-- Câu 13: Nhân viên có tổng Freight > 1000--
WITH EmpFreight AS (
    SELECT EmployeeID, SUM(Freight) AS TongFreight
    FROM Orders
    GROUP BY EmployeeID
)
SELECT E.EmployeeID, E.FirstName, E.LastName, F.TongFreight
FROM EmpFreight F
JOIN Employees E ON F.EmployeeID = E.EmployeeID
WHERE F.TongFreight > 1000;



-- Câu 14: Khách hàng VIP--
WITH CustomerFreight AS (
    SELECT CustomerID, SUM(Freight) AS TongFreight
    FROM Orders
    GROUP BY CustomerID
)
SELECT C.CustomerID, C.CompanyName, F.TongFreight
FROM CustomerFreight F
JOIN Customers C ON F.CustomerID = C.CustomerID
WHERE F.TongFreight >= 10000;



-- Câu 15: Doanh thu theo năm--
WITH Revenue AS (
    SELECT YEAR(O.OrderDate) AS Nam,
           SUM(OD.UnitPrice * OD.Quantity) AS DoanhThu
    FROM Orders O
    JOIN [Order Details] OD ON O.OrderID = OD.OrderID
    GROUP BY YEAR(O.OrderDate)
)
SELECT * FROM Revenue;

-- Câu 16: Phân loại khách hàng--
WITH CustomerFreight AS (
    SELECT CustomerID, SUM(Freight) AS TongFreight
    FROM Orders
    GROUP BY CustomerID
)
SELECT C.CustomerID, C.CompanyName,
       CASE
           WHEN F.TongFreight >= 10000 THEN N'VIP'
           ELSE N'Thường'
       END AS LoaiKhach
FROM CustomerFreight F
JOIN Customers C ON F.CustomerID = C.CustomerID;



-- Câu 17: Cây quản lý nhân viên--
WITH EmpCTE AS (
    SELECT EmployeeID, FirstName, LastName, ReportsTo, 0 AS Cap
    FROM Employees
    WHERE ReportsTo IS NULL

    UNION ALL

    SELECT E.EmployeeID, E.FirstName, E.LastName, E.ReportsTo, C.Cap + 1
    FROM Employees E
    JOIN EmpCTE C ON E.ReportsTo = C.EmployeeID
)
SELECT * FROM EmpCTE;



-- Câu 18: Tên nhân viên + cấp bậc--
WITH EmpCTE AS (
    SELECT EmployeeID,
           FirstName + ' ' + LastName AS HoTen,
           ReportsTo,
           0 AS Cap
    FROM Employees
    WHERE ReportsTo IS NULL

    UNION ALL

    SELECT E.EmployeeID,
           E.FirstName + ' ' + E.LastName,
           E.ReportsTo,
           C.Cap + 1
    FROM Employees E
    JOIN EmpCTE C ON E.ReportsTo = C.EmployeeID
)
SELECT HoTen, Cap
FROM EmpCTE;


-- Câu 19: Nhân viên cấp dưới của quản lý ID = 2--
WITH SubEmp AS (
    SELECT EmployeeID, FirstName, LastName, ReportsTo
    FROM Employees
    WHERE ReportsTo = 2

    UNION ALL

    SELECT E.EmployeeID, E.FirstName, E.LastName, E.ReportsTo
    FROM Employees E
    JOIN SubEmp S ON E.ReportsTo = S.EmployeeID
)
SELECT * FROM SubEmp;

-- Câu 20: Đếm số cấp quản lý--
WITH LevelCTE AS (
    SELECT EmployeeID, ReportsTo, 0 AS SoCap
    FROM Employees
    WHERE ReportsTo IS NULL

    UNION ALL

    SELECT E.EmployeeID, E.ReportsTo, C.SoCap + 1
    FROM Employees E
    JOIN LevelCTE C ON E.ReportsTo = C.EmployeeID
)
SELECT EmployeeID, SoCap
FROM LevelCTE;