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
