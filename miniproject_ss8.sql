use ss_8;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender ENUM('M','F') NOT NULL,
    birth_date DATE
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name, email, gender, birth_date) VALUES
('Nguyen Van A','a@gmail.com','M','2000-01-01'),
('Tran Thi B','b@gmail.com','F','1998-05-10'),
('Le Van C','c@gmail.com','M','2002-03-15'),
('Pham Thi D','d@gmail.com','F','1995-07-20'),
('Hoang Van E','e@gmail.com','M','2001-09-09');

INSERT INTO Category(category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thể thao');

INSERT INTO Product(product_name, price, category_id) VALUES
('Laptop',1500,1),
('Điện thoại',800,1),
('Áo thun',20,2),
('Quần jean',40,2),
('Nồi cơm',60,3),
('Sách SQL',15,4),
('Giày thể thao',100,5);

INSERT INTO Orders(customer_id, order_date) VALUES
(1,'2024-01-01'),
(2,'2024-01-05'),
(1,'2024-02-10'),
(3,'2024-03-15'),
(4,'2024-04-01');

INSERT INTO Order_Detail(order_id, product_id, quantity, price) VALUES
(1,1,1,1500),
(1,3,2,20),
(2,2,1,800),
(3,4,1,40),
(4,5,1,60),
(5,7,2,100);

-- cập nhật giá sản phẩm
UPDATE Product
SET price = 1800
WHERE product_id = 1;

-- cập nhật email khách hàng
UPDATE Customer
SET email = 'newa@gmail.com'
WHERE customer_id = 1;

-- xóa chi tiết đơn hàng
DELETE FROM Order_Detail
WHERE order_id = 5 AND product_id = 7;

-- truy vấn
SELECT 
    full_name,
    email,
    CASE 
        WHEN gender = 'M' THEN 'Nam'
        ELSE 'Nữ'
    END AS gioi_tinh
FROM Customer;

-- 3 khách trẻ nhất
SELECT full_name,
       YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id, c.full_name, o.order_date
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT c.category_name, COUNT(p.product_id) AS total_product
FROM Product p
JOIN Category c ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT product_name, price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id FROM Orders
);

SELECT c.category_name, SUM(od.quantity * od.price) AS revenue
FROM Order_Detail od
JOIN Product p ON od.product_id = p.product_id
JOIN Category c ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING SUM(od.quantity * od.price) > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(quantity * price) AS total_revenue
        FROM Order_Detail
        GROUP BY order_id
    ) t
);

SELECT *
FROM Product p
WHERE price = (
    SELECT MAX(price)
    FROM Product
    WHERE category_id = p.category_id
);

SELECT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id IN (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);