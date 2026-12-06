CREATE PROC proc_age(@code CHAR(6),@age INT OUTPUT)
AS
    DECLARE @birth VARCHAR(4),@today VARCHAR(4)
    SELECT @birth = DATENAME(yy, BirthDate)
    FROM person
    WHERE P_no = @code
    SELECT @today = DATENAME(yy, GETDATE())
    SELECT @age = CONVERT(INT, @today) - CONVERT(INT, @birth)

GO

DECLARE @result INT
EXEC proc_age '000001', @result OUTPUT
SELECT @result

  DROP PROC proc_age
