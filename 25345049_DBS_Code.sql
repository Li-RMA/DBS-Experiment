-- ========================== 综合实验 阶段一 任务1：建库建表 ==========================
-- 创建数据库TPCH，字符集utf8mb4
CREATE DATABASE IF NOT EXISTS TPCH CHARACTER SET utf8mb4;

-- 切换到TPCH数据库
USE TPCH;

-- 1.地区表 Region
CREATE TABLE Region(
    regionkey INT,
    name CHAR(25),
    comment VARCHAR(152),
    CONSTRAINT PK_Region PRIMARY KEY (regionkey)
);

-- 2.国家表 Nation
CREATE TABLE Nation (
    nationkey INT,
    name CHAR(25),
    regionkey INT,
    comment VARCHAR(152),
    CONSTRAINT PK_Nation PRIMARY KEY (nationkey),
    CONSTRAINT FK_Nation_Region FOREIGN KEY (regionkey) REFERENCES Region(regionkey)
);

-- 3.供应商表 Supplier
CREATE TABLE Supplier (
    suppkey INT,
    name CHAR(25),
    address VARCHAR(40),
    nationkey INT,
    phone CHAR(15),
    acctbal DECIMAL(10, 2),
    comment VARCHAR(101),
    CONSTRAINT PK_Supplier PRIMARY KEY (suppkey),
    CONSTRAINT FK_Supplier_Nation FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);

-- 4.零件表 Part
CREATE TABLE Part(
    partkey INT,
    name VARCHAR(55),
    mfgr CHAR(25),
    brand CHAR(10),
    type VARCHAR(25),
    size INT,
    container CHAR(10),
    retailprice DECIMAL(10, 2),
    comment VARCHAR(23),
    CONSTRAINT PK_Part PRIMARY KEY (partkey),
    -- 新增CHECK约束：零件零售价必须大于0
    CONSTRAINT CK_Part_Price CHECK(retailprice > 0)
);

-- 5.零件供应商联系表 PartSupp 
CREATE TABLE PartSupp (
    partkey INT,
    suppkey INT,
    availqty INT,
    supplycost DECIMAL(10, 2),
    comment VARCHAR(199),
    CONSTRAINT PK_PartSupp PRIMARY KEY (partkey, suppkey),
    CONSTRAINT FK_PartSupp_Part FOREIGN KEY (partkey) REFERENCES Part(partkey),
    CONSTRAINT FK_PartSupp_Supplier FOREIGN KEY (suppkey) REFERENCES Supplier(suppkey),
    -- 新增CHECK约束：可用数量大于等于0
    CONSTRAINT CK_PartSupp_AvailQty CHECK(availqty >= 0)
);

-- 6.顾客表 Customer
CREATE TABLE Customer (
    custkey INT,
    name VARCHAR(25),
    address VARCHAR(40),
    nationkey INT,
    phone CHAR(15),
    acctbal DECIMAL(10, 2),
    mktsegment CHAR(10),
    comment VARCHAR(117),
    CONSTRAINT PK_Customer PRIMARY KEY (custkey),
    CONSTRAINT FK_Customer_Nation FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);

-- 7.订单表 Orders
CREATE TABLE Orders(
    orderkey INT,
    custkey INT,
    orderstatus CHAR(1),
    totalprice DECIMAL(10, 2),
    orderdate DATE,
    orderpriority CHAR(15),
    clerk CHAR(15),
    shippriority INT,
    comment VARCHAR(79),
    CONSTRAINT PK_Orders PRIMARY KEY (orderkey),
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (custkey) REFERENCES Customer(custkey)
);

-- 8.订单明细表 Lineitem
CREATE TABLE Lineitem (
    orderkey INT,
    partkey INT,
    suppkey INT,
    linenumber INT,
    quantity DECIMAL(10, 2),
    extendedprice DECIMAL(10, 2),
    discount DECIMAL(10, 2),
    tax DECIMAL(10, 2),
    returnflag CHAR(1),
    linestatus CHAR(1),
    shipdate DATE,
    commitdate DATE,
    receiptdate DATE,
    shipinstruct CHAR(25),
    shipmode CHAR(10),
    comment VARCHAR(44),
    CONSTRAINT PK_Lineitem PRIMARY KEY (orderkey, linenumber),
    CONSTRAINT FK_Lineitem_Orders FOREIGN KEY (orderkey) REFERENCES Orders(orderkey),
    CONSTRAINT FK_Lineitem_PartSupp FOREIGN KEY (partkey, suppkey) REFERENCES PartSupp(partkey, suppkey)
);
/*
建表顺序：Region--Nation--Supplier--Part-PartSupp--CustomerOrders--Lineitem
建表必须按照依赖关系先后创建的原因：外键约束要求子表的外键引用父表的主键。
如果先创建子表，此时被引用的父表还不存在，数据库找不到对应的主键，建表就会报错。
所以要先创建没有外键依赖的父表，再创建依赖它的子表。
*/

-- ========================== 阶段一 任务2：插入测试数据 ==========================
USE TPCH;

-- 1. 插入地区数据 (Region)
INSERT INTO Region (regionkey, name, comment) VALUES
(0, 'AFRICA', 'Africa region'),
(1, 'AMERICA', 'America region'),
(2, 'ASIA', 'Asia region');

-- 2. 插入国家数据 (Nation)
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES
(1, 'ALGERIA', 0, 'Located in Africa'),
(2, 'BRAZIL', 1, 'Located in America'),
(3, 'CHINA', 2, 'Located in Asia');

-- 3. 插入供应商数据 (Supplier)
-- 改动1：包含亚洲、美洲不同国家的供应商
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
VALUES
(101, '金仓集团', '北京市海淀区', 3, '138‑0011‑0011', 50000.00, '知名国产数据库厂商'),
(102, '华为', '深圳市龙岗区', 3, '139‑0012‑0012', 80000.00, '通信与IT设备供应商'),
(103, '海外供应商A', 'Rio de Janeiro', 2, '137‑0013‑0013', 30000.00, 'America supplier');

-- 4. 插入零件数据 (Part)
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment) VALUES
(1, '螺丝钉A', 'MFGR#1', 'BRAND#11', 'SMALL', 1, 'SM BOX', 0.50, 'Standard screw'),
(2, '芯片B', 'MFGR#2', 'BRAND#22', 'MEDIUM', 5, 'MD PKG', 150.00, 'High‑performance chip'),
(3, '外壳C', 'MFGR#1', 'BRAND#11', 'LARGE', 50, 'LG CASE', 80.00, 'Plastic case');

-- 5. 插入零件供应商联系数据 (PartSupp)
-- 改动2:同一零件由多个供应商提供；availqty=5 < 10，用于后续触发器测试
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment) VALUES
(1, 101, 10000, 0.20, '金仓集团供应螺丝钉A'),
(1, 103, 5, 0.28, '海外供应商A供应螺丝钉A'),
(2, 101, 500, 140.00, '金仓集团供应芯片B'),
(3, 102, 2000, 60.00, '华为供应外壳C');

-- 6. 插入顾客数据 (Customer)
-- 改动3：包含亚洲、美洲不同国家的顾客
INSERT INTO Customer (custkey, name, address, nationkey, phone, acctbal,
mktsegment, comment) VALUES
(201, '苏举库', '上海市浦东新区', 3, '186‑1111‑2222', 12000.00, 'BUILDING', '重要客户'),
(202, '张三', '广州市天河区', 3, '186‑3333‑4444', 8500.00, 'AUTOMOBILE', '普通客户'),
(203, 'John Smith', 'Rio de Janeiro', 2, '188‑5555‑6666', 25000.00, 'HOUSEHOLD', 'Overseas customer');

-- 7. 插入订单数据 (Orders)
-- 改动4:苏举库拥有多笔订单，满足同一顾客有多笔订单场景
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate,
orderpriority, clerk, shippriority, comment) VALUES
(1001, 201, 'F', 1680.50, '2026‑11‑03', '1‑URGENT', 'Clerk#01', 0, '苏举库的订单1'),
(1002, 202, 'O', 800.00, '2026‑10‑27', '3‑MEDIUM', 'Clerk#02', 1, '张三的订单'),
(1003, 201, 'F', 500.00, '2026‑10‑17', '5‑LOW', 'Clerk#01', 1, '苏举库的订单2');

-- 8. 插入订单明细数据 (Lineitem)
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity,
extendedprice, discount, tax, returnflag, linestatus, shipdate, commitdate,
receiptdate, shipinstruct, shipmode, comment) VALUES
(1001, 2, 101, 1, 10, 1500.00, 0.05, 0.08, 'N', 'F', '2026‑11‑07', '2026‑11‑04',
'2026‑11‑08', 'TAKE BACK RETURN', 'AIR', '明细1'),
(1001, 1, 101, 2, 500, 250.00, 0.05, 0.08, 'N', 'F', '2026‑11‑07', '2026‑11‑04',
'2026‑11‑08', 'TAKE BACK RETURN', 'AIR', '明细2'),
(1002, 3, 102, 1, 10, 800.00, 0.0, 0.08, 'A', 'F', '2026‑11‑01', '2026‑10‑28',
'2026‑11‑02', 'DELIVER IN PERSON', 'TRUCK', '明细3'),
(1003, 1, 103, 1, 1000, 250.00, 0.0, 0.0, 'R', 'F', '2026‑10‑21', '2026‑10‑18',
'2026‑10‑22', 'NONE', 'MAIL', '明细4');

-- 插入顺序：Region--Nation--Supplier--Part-PartSupp--CustomerOrders--Lineitem
-- 验证查询：查看PartSupp表，确认availqty=5记录存在
SELECT * FROM PartSupp;


-- ========================== 阶段二 任务3：完整性约束验证 ==========================
USE TPCH;

-- 1. 主键冲突：向 Region 插入重复 regionkey
INSERT INTO Region(regionkey, name, comment)
VALUES(0, 'TEST_REGION', '主键重复测试');
/*
报错原因：regionkey 是 Region 的主键，主键要求唯一、非空。
表中已经存在 regionkey=0，再次插入相同主键，违反实体完整性。
*/

-- 2. 外键冲突（插入）：向 Nation 插入一条 regionkey 在 Region 不存在的记录
INSERT INTO Nation(nationkey, name, regionkey, comment)
VALUES(99, 'TestCountry', 999, '外键不存在测试');
/*
报错原因：Nation 的 regionkey 是外键，引用 Region 的主键。
Region 中没有 regionkey=999，违反参照完整性。
*/

-- 3. 外键冲突（删除）：删除 Region 中被 Nation 引用的记录
DELETE FROM Region WHERE regionkey = 0;
/*
报错原因：regionkey=0 已经被 Nation 表中的记录引用，默认外键策略是 RESTRICT。
不能直接删除父表中正在被引用的元组，违反参照完整性。
*/

-- 4. 检查约束冲突：两条 CHECK 测试
-- 向 Part 插入 retailprice <= 0
INSERT INTO Part(partkey, name, mfgr, brand, type, size, container, retailprice, comment)
VALUES(99, 'TestPart', 'MFGR#99', 'BRAND#99', 'TEST', 10, 'BOX', 0, '价格非法测试');
-- 向 PartSupp 插入 availqty < 0
INSERT INTO PartSupp(partkey, suppkey, availqty, supplycost, comment)
VALUES(1, 101, -5, 0.20, '库存负数测试');
/*
报错原因：
CK_Part_Price 要求 retailprice > 0；
CK_PartSupp_AvailQty 要求 availqty >= 0；
插入数据不满足 CHECK 条件，违反用户定义完整性。
*/

-- ========================== 阶段二 任务4：级联删除设计 ==========================
-- 适合从头开始建表，此处已经跑完阶段一建好了表，运行会报错
USE TPCH;

-- 修改后的 Nation 表建表语句（增加 ON DELETE CASCADE）
CREATE TABLE Nation (
    nationkey INT PRIMARY KEY,
    name CHAR(25),
    regionkey INT,
    comment VARCHAR(152),
    -- 修改后的Nation外键定义
    CONSTRAINT FK_Nation_Region FOREIGN KEY (regionkey) REFERENCES Region(regionkey) ON DELETE CASCADE
    /*
    效果：删除 Region 中某一条地区记录时，数据库自动删除 Nation 内
    所有 regionkey 和它相等的国家记录，实现级联删除。
    不加该选项时默认是 RESTRICT：存在子表引用则不允许删除父表记录，会报错。
    */
);

-- ========================== 阶段三 任务5：聚合统计与分组查询 ==========================
USE TPCH;

-- 按供应商所在国家分组统计
SELECT 
    N.name AS 国家名称,
    COUNT(DISTINCT S.suppkey) AS 供应商数量,
    COUNT(DISTINCT PS.partkey) AS 提供的零件种类数,
    SUM(PS.availqty) AS 总可用库存量,
    AVG(PS.supplycost) AS 平均供应价格
FROM Nation N, Supplier S, PartSupp PS
WHERE N.nationkey = S.nationkey 
  AND S.suppkey = PS.suppkey
GROUP BY N.name
HAVING SUM(PS.availqty) > 500;

-- ========================== 阶段三 任务6：嵌套/相关子查询 ==========================
USE TPCH;

-- 查询余额高于自己所在国家平均余额的顾客
SELECT 
    C.name AS 顾客姓名,
    N.name AS 国家名称,
    C.acctbal AS 顾客账户余额
FROM Customer C, Nation N
WHERE C.nationkey = N.nationkey
  AND C.acctbal > (
      SELECT AVG(C2.acctbal)
      FROM Customer C2
      WHERE C2.nationkey = C.nationkey
  );


-- 加分：从未下过任何订单的顾客，NOT EXISTS 子查询
SELECT C.name AS 顾客姓名
FROM Customer C
WHERE NOT EXISTS (
    SELECT *
    FROM Orders O
    WHERE O.custkey = C.custkey
);

-- ========================== 阶段四 任务7：库存预警触发器设计 ==========================
USE TPCH;

-- 1. 创建预警日志表 StockAlert_Log
CREATE TABLE StockAlert_Log (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    partkey INT,
    suppkey INT,
    alert_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
/*
alert_id 自增主键；
alert_time 默认取当前时间，插入时不用手动赋值。
*/

-- 2. 创建 AFTER UPDATE 触发器 trg_partsupp_lowstock
DELIMITER //
CREATE TRIGGER trg_partsupp_lowstock
AFTER UPDATE ON PartSupp
FOR EACH ROW
BEGIN
    IF NEW.availqty < 10 AND OLD.availqty >= 10 THEN
        INSERT INTO StockAlert_Log(partkey, suppkey)
        VALUES (NEW.partkey, NEW.suppkey);
    END IF;
END //
DELIMITER ;
/*
行级触发器，PartSupp 更新后触发；
条件：更新后库存 <10，更新前库存 >=10，才写入预警日志；
alert_time 有默认值，插入时不用指定。
*/

-- 3. 测试触发器
-- 情况1：50 → 5，满足条件，触发预警
UPDATE PartSupp SET availqty = 5 WHERE partkey = 1 AND suppkey = 101;

-- 情况2：15 → 12，不满足条件，不触发预警
UPDATE PartSupp SET availqty = 12 WHERE partkey = 2 AND suppkey = 101;

-- 查看预警日志验证
SELECT * FROM StockAlert_Log;

