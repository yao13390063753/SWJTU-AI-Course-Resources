SELECT Cust_no, Cust_name FROM customer WHERE City = N'北京'
UNION
SELECT Cust_no, Cust_name FROM customer WHERE City = N'上海';

