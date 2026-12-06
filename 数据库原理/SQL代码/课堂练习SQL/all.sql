USE DBLab
GO

--11.12
SELECT * FROM person;

--11.13
SELECT DISTINCT Deptname FROM person;

SELECT * FROM person
where P_boss IS NULL
AND Sex = N'女';

SELECT *
FROM person
WHERE P_name IN (N'林峰', N'谢志文', N'罗向东');

SELECT * FROM salary
where p_no BETWEEN '000003' AND '000008'
ORDER BY Fact ASC;

SELECT P_no 工号,2*base+1.5*bonus AS 实际收入
FROM salary 
where p_no = '000002';

--11.14
USE DBLab;
GO

SELECT Deptname
FROM person JOIN salary ON person.P_no = salary.P_no
GROUP BY Deptname
HAVING AVG(Bonus) > 200
ORDER BY AVG(Bonus) DESC;

SELECT COUNT(*) AS 订单总数,SUM(Order_total) AS 订单总额
FROM orderdetail JOIN customer ON orderdetail.Cust_no = customer.Cust_no
AND customer.City = N'上海'
GROUP BY orderdetail.Cust_no

--11.15
USE DBLab;
GO

--1
--SELECT * FROM orderdetail
--JOIN person ON orderdetail.P_no = person.P_no	
--WHERE Deptname = N'培训部'

SELECT person.P_no,
       COUNT(*) AS 订单总数,
       SUM(Order_total) AS 订单总额
FROM orderdetail
JOIN person ON orderdetail.P_no = person.P_no	
WHERE Deptname = N'培训部'
GROUP BY person.P_no;


--2
--SELECT * FROM person AS p1
--WHERE p1.Date_hired < (
--	SELECT p2.Date_hired FROM person AS p2
--	WHERE p1.p_boss = p2.p_no
--);

--自联结
SELECT p1.P_no, p1.P_name
FROM person AS p1,person AS p2
WHERE p1.Date_hired < p2.Date_hired AND
	p1.P_boss = p2.P_no;

--3
SELECT * FROM customer
WHERE Cust_no IN(
	SELECT o1.Cust_no FROM orderdetail AS o1,orderdetail AS o2
	WHERE o1.Order_no != o2.Order_no AND o1.Cust_no = o2.Cust_no
);

--4
SELECT DISTINCT p1.P_no, p1.P_name, p1.Sex, p1.Deptname
FROM person AS p1,person AS p2
WHERE p1.P_no != p2.P_no AND p1.P_name = p2.P_name;


--11.16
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
	AND city = '成都'
);

--4
SELECT cust_name,sex,Birthdate,city,discount
FROM customer
WHERE cust_no NOT IN ( 
	SELECT cust_no FROM orderdetail
	 WHERE Order_date >= DATEADD(YEAR, -1, GETDATE())
);

--11.17
SELECT cust_name,sex,Birthdate,city,discount
FROM customer
WHERE cust_no IN(
	SELECT o1.cust_no FROM orderdetail o1,orderdetail o2
	WHERE o1.Cust_no = o2.Cust_no AND o1.Order_no != o2.Order_no);


SELECT cust_name,sex,Birthdate,city,discount FROM customer AS c
WHERE EXISTS(
	SELECT * FROM orderdetail AS o
    WHERE o.Cust_no = c.Cust_no
    GROUP BY o.Cust_no
    HAVING MAX(Order_total) > 100000
        OR SUM(Order_total) > 200000
);

--11.18
SELECT Cust_no, Cust_name FROM customer WHERE City = N'北京'
UNION
SELECT Cust_no, Cust_name FROM customer WHERE City = N'上海';

