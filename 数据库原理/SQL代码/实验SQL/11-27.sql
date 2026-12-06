USE DBLab_Check
GO

CREATE RULE Discount_rule AS @Discount BETWEEN 0.50 AND 1.00;
GO
sp_bindrule 'Discount_rule', 'customer.Discount'
GO

CREATE RULE Sex_rule AS @Sex IN ('ÄÐ', 'Å®');
GO
sp_bindrule 'Sex_rule', 'person.Sex';
GO

EXEC sp_unbindrule 'person.Sex';
GO
DROP RULE Sex_rule;
GO
