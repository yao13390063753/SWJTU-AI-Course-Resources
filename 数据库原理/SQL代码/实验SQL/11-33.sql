
USE DBLab_Check;
GO

INSERT INTO orderdetail
    (Order_no, Cust_no, P_no, Order_total, Order_date)
VALUES
    ('CX88', '000009', '000010', 120000, '20050717');
GO

-- 为第（2）题准备一条测试订单
IF NOT EXISTS (
    SELECT 1 FROM orderdetail WHERE Order_no = 'CX2222'
)
BEGIN
    INSERT INTO orderdetail
        (Order_no, Cust_no, P_no, Order_total, Order_date)
    VALUES
        ('CX2222', '000009', '000001', 2000, '20261002');
END;
GO
1
-- （2）将 CX2222 订单的员工编号改为 000010
UPDATE orderdetail
SET P_no = '000010'
WHERE Order_no = 'CX2222';
GO

-- （3）删除 AS0058 订单
DELETE FROM orderdetail
WHERE Order_no = 'AS0058';
GO
