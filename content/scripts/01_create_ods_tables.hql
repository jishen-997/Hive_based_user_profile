-- ============================================
-- 第1步：创建ODS原始数据层
-- ODS层不做清洗，保持原始数据格式
-- 使用外部表，数据存储在HDFS上
-- ============================================

-- 创建数据库（如果还没有的话）
CREATE DATABASE IF NOT EXISTS user_profile;
USE user_profile;

-- -------------------------------------------
-- 1.1 用户行为事件表 ods_events
-- 字段说明：
--   event_time: 事件发生的毫秒级时间戳
--   visitorid:  用户ID（访客ID）
--   event:      事件类型（view=浏览, addtocart=加购, transaction=购买）
--   itemid:     商品ID
--   transactionid: 交易ID（只有购买事件才有值）
-- -------------------------------------------
DROP TABLE IF EXISTS ods_events;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_events (
    event_time      BIGINT      COMMENT '事件时间戳（毫秒）',
    visitorid       BIGINT      COMMENT '用户ID',
    event           STRING      COMMENT '事件类型',
    itemid          BIGINT      COMMENT '商品ID',
    transactionid   STRING      COMMENT '交易ID'
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/user_profile/ods/events'
TBLPROPERTIES ("skip.header.line.count"="1");

-- -------------------------------------------
-- 1.2 商品属性表 ods_item_properties
-- 字段说明：
--   timestamp: 属性记录的时间戳
--   itemid:    商品ID
--   property:  属性名（如categoryid、available等）
--   value:     属性值
-- -------------------------------------------
DROP TABLE IF EXISTS ods_item_properties;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_item_properties (
    event_time  BIGINT      COMMENT '时间戳（毫秒）',
    itemid      BIGINT      COMMENT '商品ID',
    property    STRING      COMMENT '属性名',
    value       STRING      COMMENT '属性值'
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/user_profile/ods/item_properties'
TBLPROPERTIES ("skip.header.line.count"="1");

-- -------------------------------------------
-- 1.3 类目树表 ods_category_tree
-- 字段说明：
--   categoryid: 类目ID
--   parentid:   父类目ID（顶级类目为空）
-- -------------------------------------------
DROP TABLE IF EXISTS ods_category_tree;
CREATE EXTERNAL TABLE IF NOT EXISTS ods_category_tree (
    categoryid  INT     COMMENT '类目ID',
    parentid    INT     COMMENT '父类目ID'
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/user_profile/ods/category_tree'
TBLPROPERTIES ("skip.header.line.count"="1");

-- 验证数据是否加载成功
SELECT 'ods_events' AS table_name, COUNT(*) AS row_count FROM ods_events
UNION ALL
SELECT 'ods_item_properties', COUNT(*) FROM ods_item_properties
UNION ALL
SELECT 'ods_category_tree', COUNT(*) FROM ods_category_tree;
