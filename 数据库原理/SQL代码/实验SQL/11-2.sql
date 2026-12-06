USE DBLab_Check;
GO
CREATE TABLE person
(
	P_no CHAR(6) PRIMARY KEY,
	P_name VARCHAR(10) NOT NULL,
	Sex CHAR(2) NOT NULL,
	BirthDate DATETIME NULL,
	Date_hired DATETIME NOT NULL,
	Deptname VARCHAR(10) NOT NULL DEFAULT N'≈‡—µ≤ø',
	P_boss CHAR(6) NULL,
	CONSTRAINT birth_hire_check
		CHECK (BirthDate < Date_hired)
);


GO

CREATE TABLE salary
(
    P_no CHAR(6) NOT NULL PRIMARY KEY,
    Base DECIMAL(8,2) NOT NULL,
    Bonus DECIMAL(7,2) NULL,
    Fact AS (Base + Bonus),

    CONSTRAINT FK_salary_person
        FOREIGN KEY (P_no)
        REFERENCES person(P_no)
);

GO


CREATE TABLE customer
(
    Cust_no CHAR(6) PRIMARY KEY,
    Cust_name VARCHAR(10) NOT NULL,
    Sex CHAR(2) NOT NULL,
    BirthDate DATETIME NULL,
    City VARCHAR(10) NULL,
    Discount DECIMAL(4,2) NOT NULL DEFAULT 1.00,

    CONSTRAINT discount_check
        CHECK (Discount BETWEEN 0.50 AND 1.00)
);

GO



CREATE TABLE orderdetail
(
    Order_no CHAR(6) PRIMARY KEY
        CONSTRAINT Order_no_constraint
        CHECK (Order_no LIKE '[A-Z][A-Z][0-9][0-9][0-9][0-9]'),

    Cust_no CHAR(6) NOT NULL,
    P_no CHAR(6) NOT NULL,
    Order_total INT NOT NULL,
    Order_date DATETIME NOT NULL,

    CONSTRAINT person_contr
        FOREIGN KEY (P_no)
        REFERENCES person(P_no)
        ON DELETE NO ACTION
        ON UPDATE CASCADE,

    CONSTRAINT customer_contr
        FOREIGN KEY (Cust_no)
        REFERENCES customer(Cust_no)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
