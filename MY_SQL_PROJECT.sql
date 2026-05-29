create database med_supply_chain;
use med_supply_chain;
SET GLOBAL local_infile = 1;
CREATE TABLE IF NOT EXISTS consumption_facility_cleaned (
    Patient_ID              VARCHAR(10),
    Region                  VARCHAR(50),
    Medicine_ID             VARCHAR(20),
    DrugName                VARCHAR(255),
    Daily_Consumption_Units DOUBLE,
    Out_of_Stock_Days       INT,
    Wastage_Units           INT,
    Bed_Days                INT,
    Supplies_Used           VARCHAR(255),
    Total_Consumption       DOUBLE,
    Stockout_Flag           INT,
    Wastage_Flag            INT,
    Consumption_per_Bed     DOUBLE
);
LOAD DATA LOCAL INFILE 'E:/niit/PROJECT/Dataset/consumption_facility_cleaned.csv'
INTO TABLE consumption_facility_cleaned
CHARACTER SET utf8
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Patient_ID, Region, Medicine_ID, DrugName, Daily_Consumption_Units,
 Out_of_Stock_Days, Wastage_Units, Bed_Days, Supplies_Used,
 Total_Consumption, Stockout_Flag, Wastage_Flag, Consumption_per_Bed);
 
 CREATE TABLE IF NOT EXISTS demand_sales_cleaned (
    Order_ID          VARCHAR(10),      -- max in data: 6
    Order_Date        DATE,
    Patient_ID        VARCHAR(10),      -- max in data: 4
    Dept              VARCHAR(50),      -- max in data: 11
    Specialisation    VARCHAR(50),      -- max in data: 16
    Medicine_ID       VARCHAR(20),      -- max in data: 9
    DrugName          VARCHAR(300),     -- max in data: 209 (long drug names!)
    Formulation       VARCHAR(20),      -- max in data: 6
    Quantity          INT,
    ReturnQuantity    INT,
    Final_Cost        DOUBLE,
    Final_Sales       DOUBLE,
    RtnMRP            DOUBLE,
    Order_Status      VARCHAR(20),      -- max in data: 9
    Delivery_Date     DATE,
    Lead_Time_Days    INT,
    Delivered_Flag    VARCHAR(10),      -- max in data: 5
    Delivery_Delay    DOUBLE,
    Return_Percentage DOUBLE,
    Profit            DOUBLE,
    Order_Month       VARCHAR(10),      -- max in data: 7
    Lead_Time_Final   INT
);

LOAD DATA LOCAL INFILE 'E:/niit/PROJECT/Dataset/demand_sales_cleaned.csv'
INTO TABLE demand_sales_cleaned
CHARACTER SET utf8
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Order_ID, Order_Date, Patient_ID, Dept, Specialisation, Medicine_ID, DrugName,
 Formulation, Quantity, ReturnQuantity, Final_Cost, Final_Sales, RtnMRP,
 Order_Status, @Delivery_Date, Lead_Time_Days, Delivered_Flag, @Delivery_Delay,
 @Return_Percentage, Profit, Order_Month, Lead_Time_Final)
SET
    Delivery_Date     = NULLIF(@Delivery_Date, ''),
    Delivery_Delay    = NULLIF(@Delivery_Delay, ''),
    Return_Percentage = NULLIF(@Return_Percentage, '');
    
CREATE TABLE IF NOT EXISTS inventory_stock_cleaned (
    Medicine_ID             VARCHAR(20),       -- max in data: 9
    DrugName                VARCHAR(300),      -- max in data: 209
    Formulation             VARCHAR(20),       -- max in data: 9
    Category                VARCHAR(30),       -- max in data: 17
    Batch_No                VARCHAR(15),       -- max in data: 9
    Manufacture_Date        DATE,
    Expiry_Date             DATE,
    Current_Stock           INT,
    Min_Required            INT,
    Max_Capacity            INT,
    Unit_Cost               DOUBLE,
    Avg_Usage_Per_Day       INT,
    Restock_Lead_Time_Days  INT,
    Reorder_Level           INT,
    Stock_Cover_Days        INT,
    Vendor_ID               VARCHAR(10),       -- max in data: 4
    Expiry_Risk             VARCHAR(5),        -- True/False
    Inventory_Gap           INT,
    Stockout_Risk           VARCHAR(5),        -- True/False
    Reorder_Flag            VARCHAR(5),        -- True/False
    Overstock_Flag          VARCHAR(5),        -- True/False
    Stock_per_Day           DOUBLE
);

LOAD DATA LOCAL INFILE 'E:/niit/PROJECT/Dataset/inventory_stock_cleaned.csv'
INTO TABLE inventory_stock_cleaned
CHARACTER SET utf8
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Medicine_ID, DrugName, Formulation, Category, Batch_No, Manufacture_Date,
 Expiry_Date, Current_Stock, Min_Required, Max_Capacity, Unit_Cost,
 Avg_Usage_Per_Day, Restock_Lead_Time_Days, Reorder_Level, Stock_Cover_Days,
 Vendor_ID, Expiry_Risk, Inventory_Gap, Stockout_Risk, Reorder_Flag,
 Overstock_Flag, Stock_per_Day);
 
 CREATE TABLE IF NOT EXISTS supplier_procurement_cleaned (
    Supplier_ID            VARCHAR(10),      -- max in data: 4
    Supplier_Name          VARCHAR(30),      -- max in data: 12
    Region                 VARCHAR(20),      -- max in data: 9
    Avg_Lead_Time_Days     INT,
    Reliability_Score      DOUBLE,
    Cost_Per_Item          DOUBLE,
    Last_Order_Date        DATE,
    Next_Delivery_Date     DATE,
    On_Time_Delivery_Rate  INT,
    Delay_Risk             VARCHAR(5),       -- True/False
    Reliability_Level      VARCHAR(10),      -- High/Low
    Poor_Performance       VARCHAR(5),       -- True/False
    Efficiency_Score       DOUBLE,
    Delivery_Gap_Days      INT
);

LOAD DATA LOCAL INFILE 'E:/niit/PROJECT/Dataset/supplier_procurement_cleaned.csv'
INTO TABLE supplier_procurement_cleaned
CHARACTER SET utf8
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Supplier_ID, Supplier_Name, Region, Avg_Lead_Time_Days, Reliability_Score,
 Cost_Per_Item, Last_Order_Date, Next_Delivery_Date, On_Time_Delivery_Rate,
 Delay_Risk, Reliability_Level, Poor_Performance, Efficiency_Score,
 Delivery_Gap_Days);
 
show tables;
SELECT * FROM consumption_facility_cleaned;
SELECT * FROM demand_sales_cleaned;
SELECT * FROM inventory_stock_cleaned;
SELECT * FROM supplier_procurement_cleaned;

-- Stored Procedures to find medicines whose stock is below reorder level. --

DELIMITER $$

CREATE PROCEDURE reorder_medicines()
BEGIN
    SELECT Medicine_ID, DrugName, Current_Stock, Reorder_Level FROM inventory_stock_cleaned WHERE Current_Stock < Reorder_Level limit 5;
END $$
DELIMITER ;

CALL reorder_medicines();

-- Add New Column --

ALTER TABLE inventory_stock_cleaned
ADD COLUMN Stock_Status VARCHAR(20);

-- Create Trigger --

DELIMITER $$

CREATE TRIGGER low_stock_trigger
BEFORE UPDATE ON inventory_stock_cleaned
FOR EACH ROW
BEGIN
    IF NEW.Current_Stock < NEW.Min_Required THEN
        SET NEW.Stock_Status = 'Low Stock';
    ELSE
        SET NEW.Stock_Status = 'Normal';
    END IF;
END $$

DELIMITER ;
SET SQL_SAFE_UPDATES = 0;

UPDATE inventory_stock_cleaned
SET Current_Stock = 5
WHERE Medicine_ID = 'M07208F17';

SET SQL_SAFE_UPDATES = 1;

SELECT Medicine_ID, DrugName, Current_Stock, Stock_Status FROM inventory_stock_cleaned WHERE Medicine_ID = 'M07208F17';

-- event scheduler --
SET GLOBAL event_scheduler = ON;

DELIMITER $$
CREATE EVENT auto_low_stock_check
ON SCHEDULE EVERY 1 MINUTE
DO
BEGIN
UPDATE inventory_stock_cleaned
SET Stock_Status = 'Low Stock'
WHERE Current_Stock < Min_Required;
UPDATE inventory_stock_cleaned
SET Stock_Status = 'Normal'
WHERE Current_Stock >= Min_Required;
END $$
DELIMITER ;

SHOW EVENTS;

-- testing ---

SET SQL_SAFE_UPDATES = 0;

UPDATE inventory_stock_cleaned SET Current_Stock = 2 WHERE Medicine_ID = 'M07208F17';
SET SQL_SAFE_UPDATES = 1;

--- testing after 1 min ----

SELECT Medicine_ID, DrugName, Current_Stock, Stock_Status FROM inventory_stock_cleaned WHERE Medicine_ID = 'M07208F17';

-- Top reliable suppliers.--

SELECT Supplier_Name,Reliability_Score,On_Time_Delivery_Rate FROM supplier_procurement_cleaned ORDER BY Reliability_Score DESC, On_Time_Delivery_Rate DESC limit 5;


-- Which ordered medicines were actually consumed?--

SELECT d.Order_ID,d.Patient_ID, d.DrugName,d.Quantity, c.Total_Consumption, c.Wastage_Units FROM demand_sales_cleaned d JOIN consumption_facility_cleaned c
ON d.Patient_ID = c.Patient_ID limit 10;

-- are high-demand medicines low in stock? --

SELECT d.DrugName,SUM(d.Quantity) AS Total_Demand,i.Current_Stock,i.Reorder_Level,CASE WHEN i.Current_Stock < i.Reorder_Level THEN 'Reorder Needed'ELSE 'Sufficient Stock'
END AS Stock_Status FROM demand_sales_cleaned d JOIN inventory_stock_cleaned i ON TRIM(d.DrugName) = TRIM(i.DrugName) GROUP BY d.DrugName, i.Current_Stock, i.Reorder_Level;

-- Which medicines frequently fall below reorder levels?
SELECT DrugName, Category,Current_Stock, Reorder_Level,(Reorder_Level - Current_Stock) AS Shortage_Units
FROM inventory_stock_cleaned WHERE Current_Stock < Reorder_Level ORDER BY Shortage_Units DESC limit 5;

-- Are there categories (antibiotics, injectables, tablets) prone to overstocking or stockouts-

select * from inventory_stock_cleaned; 

SELECT Category,
SUM(CASE 
    WHEN Current_Stock < Reorder_Level THEN 1 
    ELSE 0 
END) AS Stockout_Count,
SUM(CASE 
    WHEN Current_Stock > (0.8 * Max_Capacity) THEN 1 
    ELSE 0 
END) AS Overstock_Count,
COUNT(*) AS Total_Items
FROM inventory_stock_cleaned GROUP BY Category;

-- How do procurement KPIs (lead time, reliability, on-time rate) correlate with facility  shortages --

SELECT s.Supplier_Name, s.Avg_Lead_Time_Days, s.Reliability_Score, s.On_Time_Delivery_Rate,
COUNT(CASE 
    WHEN i.Current_Stock < i.Reorder_Level THEN 1 
END) AS Shortage_Count FROM supplier_procurement_cleaned s
JOIN inventory_stock_cleaned i ON s.Supplier_ID = i.Vendor_ID
GROUP BY s.Supplier_Name, s.Avg_Lead_Time_Days, s.Reliability_Score, s.On_Time_Delivery_Rate
ORDER BY Shortage_Count DESC limit 5;
 
 
 
 
 


