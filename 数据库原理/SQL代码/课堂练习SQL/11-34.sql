CREATE TRIGGER person_delete
ON person
FOR DELETE
AS
    IF @@rowcount=0 RETURN
    DELETE salary
    FROM salary s, deleted d
    WHERE s.P_no=d.P_no
RETURN
GO

CREATE TRIGGER salary_update
ON salary
FOR UPDATE
AS
    IF @@rowcount=0 RETURN
    IF (SELECT COUNT(*) FROM person p, inserted i
        WHERE p.P_no=i.P_no)=0
    BEGIN
        RAISERROR('员工编号不存在',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END
RETURN
GO

CREATE TRIGGER salary_insert
ON salary
FOR INSERT
AS
    IF @@rowcount=0 RETURN
    IF (SELECT COUNT(*) FROM person p, inserted i
        WHERE p.P_no=i.P_no)=0
    BEGIN
        RAISERROR('员工编号不存在',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END
RETURN
GO

/*
DROP TRIGGER person_delete
DROP TRIGGER salary_update
DROP TRIGGER salary_insert
*/