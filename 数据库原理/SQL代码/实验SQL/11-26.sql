USE DBLab;
GO

ALTER TABLE salary
ADD Month INT NOT NULL
    CONSTRAINT DF_salary_Month DEFAULT 2;
GO

ALTER TABLE salary
DROP CONSTRAINT DF_salary_Month;
GO
ALTER TABLE salary
DROP COLUMN Month;
GO

CREATE DEFAULT Base_default AS 1000;
GO
EXEC sp_bindefault 'Base_default', 'salary.Base';
GO

EXEC sp_help 'Base_default';
GO


EXEC sp_unbindefault 'salary.Base';
GO
DROP DEFAULT Base_default;
GO
