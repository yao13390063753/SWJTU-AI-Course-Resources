CREATE VIEW CustomerView AS
	SELECT cust_no,cust_name,sex,discount
	FROM customer
	WHERE city = N'北京'

SELECT * FROM CustomerView


/*CREATE VIEW TrainingView AS
SELECT person.P_no,p_name,sex,Deptname,SUM(order_total) AS 业绩
FROM person,orderdetail 
WHERE person.P_no = orderdetail.P_no
  AND Order_date > DATEADD(YEAR,-1,GETDATE())
  AND Deptname = N'培训部'
GROUP BY person.P_no,p_name,sex,Deptname

SELECT * FROM TrainingView;
*/


CREATE VIEW TrainingView AS
SELECT p2.P_no, P_name, Sex, Deptname, Achievement
FROM person AS p2
LEFT OUTER JOIN (
    SELECT p1.P_no, SUM(Order_total) AS Achievement
    FROM person AS p1, orderdetail AS o
    WHERE p1.P_no = o.P_no
      AND P_boss IS NOT NULL
      AND Order_date >= GETDATE() - 365
    GROUP BY p1.P_no
) AS p3
ON p2.P_no = p3.P_no
WHERE Deptname = N'培训部';

--DROP VIEW CustomerView
--DROP VIEW TrainingView