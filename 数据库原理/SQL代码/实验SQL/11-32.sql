USE DBLab_Check;
GO

INSERT INTO person
(P_no, P_name, Sex, BirthDate, Date_hired, Deptname, P_boss)
VALUES
('000012', N'ËÎÈ«Àñ', N'ÄÐ','19800717', '20050311', N'ÅàÑµ²¿', '000005');
GO

UPDATE person
SET P_no = '000016'
WHERE P_no = '000003';
GO

DELETE FROM person
WHERE P_no = '000001';
GO