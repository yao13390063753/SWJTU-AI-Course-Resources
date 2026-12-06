
CREATE PROC proc_addbonus(@P_no CHAR(6),@Add DEC(5,1) OUTPUT)
AS
    DECLARE @Order_total INT
    DECLARE cur_addbonus_checks CURSOR FOR
    SELECT order_total
    FROM orderdetail
    WHERE P_no = @P_no

    SELECT @Add = 0

    OPEN cur_addbonus_checks

    FETCH cur_addbonus_checks INTO @Order_total

    IF (@@FETCH_STATUS <> 0)
    BEGIN
        CLOSE cur_addbonus_checks
        DEALLOCATE cur_addbonus_checks
        RETURN
    END

    SET NOCOUNT ON

    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        IF @Order_total <= 100000
            SET @Add = @Add + 20
        ELSE
            SET @Add = @Add + @Order_total / 100000 * 30

        FETCH cur_addbonus_checks INTO @Order_total
    END

    CLOSE cur_addbonus_checks
    DEALLOCATE cur_addbonus_checks

    RETURN
GO

DECLARE @ret DEC(5,1)
EXEC proc_addbonus '000002', @Add = @ret OUTPUT
SELECT @ret