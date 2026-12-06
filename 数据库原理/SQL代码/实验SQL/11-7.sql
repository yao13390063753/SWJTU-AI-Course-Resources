
UPDATE salary
SET Base = 1800,Bonus = 160
WHERE P_no = '000006';

SELECT * FROM salary
WHERE P_no = '000006';


UPDATE salary
SET Bonus = Bonus * 0.75
WHERE NOT EXISTS (
    SELECT * FROM orderdetail
    WHERE salary.P_no = orderdetail.P_no AND
	      Order_date >= DATEADD(YEAR, -2, GETDATE())
);

SELECT * FROM salary;

