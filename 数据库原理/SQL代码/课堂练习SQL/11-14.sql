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

