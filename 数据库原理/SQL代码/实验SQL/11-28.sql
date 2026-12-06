USE DBLab_Check;
GO

ALTER TABLE salary WITH NOCHECK
ADD CONSTRAINT Bonus_check
CHECK (Bonus >= 50);
GO

EXEC sp_help 'salary';
GO

ALTER TABLE salary
DROP CONSTRAINT Bonus_check;
GO