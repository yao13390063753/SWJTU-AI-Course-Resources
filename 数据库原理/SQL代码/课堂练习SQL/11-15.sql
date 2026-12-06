USE DBLab;
GO

--1
SELECT * FROM orderdetail
JOIN person ON orderdetail.P_no = person.P_no	
WHERE Deptname = N'培训部'

SELECT person.P_no,
       COUNT(*) AS 订单总数,
       SUM(Order_total) AS 订单总额
FROM orderdetail
JOIN person ON orderdetail.P_no = person.P_no	
WHERE Deptname = N'培训部'
GROUP BY person.P_no;


--2
SELECT * FROM person AS p1
WHERE p1.Date_hired < (
	SELECT p2.Date_hired FROM person AS p2
	WHERE p1.p_boss = p2.p_no
);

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
