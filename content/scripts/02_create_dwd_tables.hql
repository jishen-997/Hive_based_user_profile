-- ============================================
-- 第2步：创建DWD明细数据层
-- DWD层对ODS原始数据进行清洗和标准化
-- 主要处理：时间格式转换、空值过滤、异常行为过滤
-- 使用ORC存储格式，提高后续查询效率
-- ============================================

USE user_profile;

-- -------------------------------------------
-- 2.1 用户行为明细表 dwd_user_behavior
-- 清洗规则：
--   1. 过滤用户ID或商品ID为空的数据
--   2. 只保留三种合法行为：view、addtocart、transaction
--   3. 将毫秒时间戳转为标准日期时间格式
--   4. 提取日期和小时字段，方便后续按时间维度统计
-- -------------------------------------------
DROP TABLE IF EXISTS dwd_user_behavior;
CREATE TABLE IF NOT EXISTS dwd_user_behavior
STORED AS ORC
AS
SELECT
    visitorid                                           AS user_id,         -- 用户ID
    itemid                                              AS item_id,         -- 商品ID
    event                                               AS event_type,      -- 行为类型
    -- 将毫秒时间戳转为标准时间字符串，如 2015-06-02 14:30:00
    from_unixtime(CAST(event_time / 1000 AS BIGINT), 'yyyy-MM-dd HH:mm:ss') AS event_time,
    -- 提取日期部分，如 2015-06-02
    from_unixtime(CAST(event_time / 1000 AS BIGINT), 'yyyy-MM-dd')          AS event_date,
    -- 提取小时部分（0-23），用于分析用户活跃时段
    CAST(from_unixtime(CAST(event_time / 1000 AS BIGINT), 'HH') AS INT)     AS event_hour,
    transactionid                                       AS transaction_id   -- 交易ID
FROM ods_events
WHERE visitorid IS NOT NULL         -- 过滤空用户
  AND itemid IS NOT NULL            -- 过滤空商品
  AND event IN ('view', 'addtocart', 'transaction');  -- 只保留三种合法行为

-- 验证清洗结果
SELECT
    event_type,
    COUNT(*) AS cnt
FROM dwd_user_behavior
GROUP BY event_type
ORDER BY cnt DESC;

-- 查看清洗后的数据样例
SELECT * FROM dwd_user_behavior LIMIT 10;
