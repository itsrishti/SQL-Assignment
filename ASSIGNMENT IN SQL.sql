CREATE TABLE books(
	BOOK_ID SERIAL PRIMARY KEY,
	Title VARCHAR(100),
	Author VARCHAR(100),
	Genre VARCHAR(50),
	Published_Year INT,
	Price NUMERIC(10,2),
	Stock INT
);

CREATE TABLE Customers(
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR(100),
	Email VARCHAR(100),
	Phone VARCHAR(15),
	City VARCHAR(50),
	Country VARCHAR(150)

);

CREATE TABLE orders(
Order_ID SERIAL PRIMARY KEY,
Customer_ID INT REFERENCES Customers(Customer_ID),
BOOK_ID INT REFERENCES books(Book_ID),
Order_Date DATE,
Quantity INT,
Total_Amount NUMERIC(10,2)

);

SELECT * FROM books;
SELECT * FROM Customers;
SELECT * FROM orders;

--1> Retrieve all books in the "Friction" genre:
select Book_ID, title, Author, Genre from books
where genre='Fiction';

SELECT * FROM books
WHERE Genre ='Fiction';

--2>Find books published after the year 1950
SELECT Book_ID, title, Author, Genre,Published_YeaR From books
WHERE Published_Year > 1950;

--3>
SELECT * FROM Customers
WHERE Country ='Canada';

--4>Sow prders placed in NOvember 2023
SELECT *
FROM orders
WHERE EXTRACT(MONTH FROM order_date) = 11
  AND EXTRACT(YEAR FROM order_date) = 2023;

  --5>Retrieve the total stock of books available
SELECT COUNT(Stock) AS total_stock
FROM books;

--6>Find the details of the most expensive book

SELECT *
FROM books
WHERE price = (SELECT MAX(price) FROM books);

--7>Show all customers who orderde more than 1 quantity of a book
select c.Name, c.Email, c.Phone, c.City, c.Country,
o.Book_ID, o.Order_Date, o.Quantity, o.Total_Amount
from customers c
inner join 
orders o
on c.customer_ID=o.customer_ID
where quantity > 1;

--8>Retrieve all orders where the total amount exceed $20
SELECT *
FROM orders
WHERE total_amount > 20;

--9>List all genres available in the books
SELECT DISTINCT(Genre) FROM books;

--10>
SELECT *
FROM books
WHERE Stock = (SELECT MIN(Stock) FROM books);

--11>
SELECT SUM(Total_Amount) AS total_revenue FROM orders;

--Advanced
--1>
SELECT b.Genre,SUM(o.Quantity) AS Total
FROM orders o
JOIN books b ON o.BOOK_ID = b.BOOK_ID
GROUP BY b.Genre;

--2>Find the average price if books in fantastic genre
SELECT AVG(Price) AS Average_price FROM books
WHERE Genre='Fantasy';

--3>
SELECT customer_id,COUNT(Order_id) AS ORDER_COUNT
FROM orders
GROUP BY customer_id
Having COUNT(Order_id) >= 2;

--4>Find the most frequently ordered book
SELECT o.BOOK_ID,b.Title ,COUNT(o.Order_ID) AS ORDER_COUNT
FROM orders o
JOIN books b ON o.BOOK_ID = b. BOOK_ID
GROUP BY o.BOOK_ID,b.Title
ORDER BY ORDER_COUNT DESC LIMIT 1;

--5>Return top 3 expensive book of fantasy genre:
SELECT * FROM books
WHERE Genre='Fantasy'
ORDER BY price DESC LIMIT 3;

--6>Retrieve the total quantity of books sld by each author:
SELECT b.Author,SUM(o.Quantity) AS Total_books_sold
FROM orders o
JOIN books b ON o.BOOK_ID = b.BOOK_ID
GROUP BY b.Author;

--7>
SELECT c.City,o.Total_Amount FROM orders o
JOIN Customers c ON c.CUSTOMER_ID = o.CUSTOMER_ID
WHERE Total_Amount >30;

--8> Calculate the stock remaining after fulfilling all orders:
SELECT c.name,c.CUSTOMER_ID,SUM(o.Total_Amount) AS Total_spent
FROM orders o
JOIN customers c ON c.CUSTOMER_ID = o.CUSTOMER_ID
GROUP BY c.CUSTOMER_ID,c.name
ORDER BY Total_spent DESC LIMIT 1;


--9> Calculate the stock remaining after fulfilling all orders:
SELECT b.BOOK_ID,b.Title,b.Stock,COALESCE(SUM(o.quantity),0) AS Order_quant,
b.Stock - COALESCE(SUM(o.quantity),0) AS Remaining
FROM books b
LEFT JOIN orders o ON b.BOOK_ID= o.BOOK_ID
GROUP BY b.BOOK_ID ORDER BY b.BOOK_ID;