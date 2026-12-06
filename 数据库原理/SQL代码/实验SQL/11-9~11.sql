CREATE VIEW CustomerView AS
	SELECT cust_no,cust_name,sex,discount
	FROM customer
	WHERE city = N'北京'

GO

SELECT * FROM CustomerView

--DROP VIEW CustomerView

/*CREATE VIEW TrainingView AS
SELECT person.P_no,p_name,sex,Deptname,SUM(order_total) AS 业绩
FROM person,orderdetail 
WHERE person.P_no = orderdetail.P_no
  AND Order_date > DATEADD(YEAR,-1,GETDATE())
  AND Deptname = N'培训部'
GROUP BY person.P_no,p_name,sex,Deptname

SELECT * FROM TrainingView;
*/

GO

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

GO
--DROP VIEW CustomerView
--DROP VIEW TrainingView




CREATE INDEX name_sort ON person(P_name);

CREATE INDEX birth_name ON person(BirthDate, P_name);

CREATE UNIQUE INDEX u_name_sort ON person(P_name);

CREATE CLUSTERED INDEX fact_idx ON salary(Fact DESC);

--(5)
DROP INDEX salary.fact_idx 

--DROP INDEX name_sort ON person
--DROP INDEX birth_name ON person


UPDATE CustomerView 
SET discount = 0.85
WHERE cust_name=N'王云'

INSERT CustomerView (cust_no,cust_name,sex)
VALUES ('000009', N'刘美萍', N'女')

SELECT * FROM CustomerView
SELECT * FROM Customer

DROP VIEW CustomerView