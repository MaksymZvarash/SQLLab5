USE PawnshopDB;

-- 1) Вивести кількість клієнтів, номер паспорта яких починається із вказаного набору цифр.
SELECT COUNT(*) AS ClientCount
FROM Client
WHERE PassportNumber LIKE 'АВ123456';

-- 2) Вивести кількість клієнтів, які народилися у вказаному місяці.
SELECT COUNT(*) AS ClientsBornInMonth
FROM Client
WHERE MONTH(BirthDate) = 5;

-- 3) Вивести кількість клієнтів із вказаним прізвищем.
SELECT COUNT(*) AS ClientsWithLastName
FROM Client
WHERE LastName = 'Сидоренко';

-- 4) Вивести інформацію про клієнтів, ім’я яких не співпадає із вказаним.
SELECT *
FROM Client
WHERE FirstName <> 'Петро';

-- 5) Вивести мінімальну та максимальну суму, видану ломбардом.
SELECT 
    MIN(LoanAmount) AS MinLoan,
    MAX(LoanAmount) AS MaxLoan
FROM Contract;

-- 6) Вивести середню суму за кожною категорією товарів.
SELECT 
    Category,
    AVG(EstimatedValue) AS AvgEstimatedValue,
    COUNT(*) AS ItemsCount
FROM Item
GROUP BY Category;

-- 8) Вивести суму комісійних, отриманих із кожного клієнта, якщо сума перевищує вказане значення,
-- а дата здачі знаходиться у вказаному діапазоні (період між двома датами).
SELECT 
    c.ClientID,
    CONCAT(c.LastName, ' ', c.FirstName, ' ', COALESCE(c.MiddleName,'')) AS FullName,
    SUM(con.Commission) AS TotalCommission
FROM Client c
JOIN Contract con ON c.ClientID = con.ClientID
WHERE con.ContractDate BETWEEN '2025-01-01' AND '2025-12-31'  -- можна вказати інший діапазон
GROUP BY c.ClientID
HAVING SUM(con.Commission) > 500;  -- можна вказати інший поріг

-- 9) Вивести ПІБ клієнтів та кількість товарів, які перейшли у власність ломбарду(тобто не були викуплені),
-- і для яких початкова ціна продажу (перше значення після переходу права власності) була більшою, ніж сума, видана клієнту.
SELECT 
    CONCAT(c.LastName, ' ', c.FirstName, ' ', COALESCE(c.MiddleName,'')) AS FullName,
    COUNT(DISTINCT i.ItemID) AS ItemsNotRedeemed
FROM Item i
JOIN Contract con ON con.ItemID = i.ItemID
JOIN Client c ON c.ClientID = con.ClientID
JOIN (
    SELECT ip.ItemID, ip.PriceValue AS FirstSalePrice
    FROM ItemPrice ip
    JOIN (
        SELECT ItemID, MIN(PriceDate) AS FirstDate
        FROM ItemPrice
        GROUP BY ItemID
    ) first_dates ON ip.ItemID = first_dates.ItemID AND ip.PriceDate = first_dates.FirstDate
) fp ON fp.ItemID = i.ItemID
WHERE 
    i.Status = 'Власність ломбарду' -- товар перейшов у власність ломбарду
    AND fp.FirstSalePrice > con.LoanAmount
GROUP BY c.ClientID;