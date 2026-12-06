--1
SELECT person.P_no, P_name, Fact FROM person,salary
WHERE person.P_no = salary.P_no
AND fact > (
	SELECT fact FROM salary WHERE P_no = '000005'
);

--2
--SELECT *
--FROM orderdetail
--WHERE Order_total > (
--	SELECT AVG(Order_total) FROM orderdetail);

SELECT Order_no, Cust_name, P_name, Order_total, Order_date
FROM orderdetail o, person p, customer c
WHERE o.Cust_no = c.Cust_no
  AND o.P_no = p.P_no
  AND Order_total > (
      SELECT AVG(Order_total)
      FROM orderdetail
  );

 
--3
SELECT person.p_no,p_name FROM person
WHERE p_no IN(
	SELECT p_no FROM orderdetail,customer
	WHERE orderdetail.cust_no = customer.cust_no
	AND city = '³É¶¼'
);

--4
SELECT cust_name,sex,Birthdate,city,discount
FROM customer
WHERE cust_no NOT IN ( 
	SELECT cust_no FROM orderdetail
	 WHERE Order_date >= DATEADD(YEAR, -1, GETDATE())
);