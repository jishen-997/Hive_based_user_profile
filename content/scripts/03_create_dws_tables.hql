-- ============================================
-- 第3步：创建DWS汇总数据层
-- DWS层面向分析主题进行聚合统计
-- 本项目主要从用户维度进行行为汇总
-- ============================================

USE user_profile;

-- -------------------------------------------
-- 3.1 用户行为汇总表 dws_user_behavior_summary
-- 按用户聚合，统计每个用户的行为指标
-- 行为得分规则：浏览=1分，加购=3分，购买=5分
-- -------------------------------------------
DROP TABLE IF EXISTS dws_user_behavior_summary;
CREATE TABLE IF NOT EXISTS dws_user_behavior_summary
STORED AS ORC
AS
SELECT
    user_id,
    -- 统计各种行为的次数
    SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END)        AS view_cnt,    -- 浏览次数
    SUM(CASE WHEN event_type = 'addtocart' THEN 1 ELSE 0 END)   AS cart_cnt,    -- 加购次数
    SUM(CASE WHEN event_type = 'transaction' THEN 1 ELSE 0 END) AS buy_cnt,     -- 购买次数
    -- 统计活跃天数（去重日期数）
    COUNT(DISTINCT event_date) AS active_days,
    -- 首次和最近活跃日期
    MIN(event_date) AS first_active_date,
    MAX(event_date) AS last_active_date,
    -- 行为综合得分：浏览1分、加购3分、购买5分
    -- 分数越高说明用户参与度越深
    SUM(
        CASE
            WHEN event_type = 'view' THEN 1
            WHEN event_type = 'addtocart' THEN 3
            WHEN event_type = 'transaction' THEN 5
            ELSE 0
        END
    ) AS behavior_score
FROM dwd_user_behavior
GROUP BY user_id;

-- 验证汇总结果
SELECT COUNT(*) AS total_users FROM dws_user_behavior_summary;

-- 查看行为得分最高的Top10用户
SELECT * FROM dws_user_behavior_summary
ORDER BY behavior_score DESC
LIMIT 10;

-- -------------------------------------------
-- 3.2 每日行为汇总表 dws_daily_behavior_summary
-- 按日期聚合，统计每天的整体行为趋势
-- 用于后续画折线图展示行为变化
-- -------------------------------------------
DROP TABLE IF EXISTS dws_daily_behavior_summary;
CREATE TABLE IF NOT EXISTS dws_daily_behavior_summary
STORED AS ORC
AS
SELECT
    event_date,
    COUNT(DISTINCT user_id) AS active_user_cnt,     -- 当日活跃用户数
    SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END)        AS view_cnt,    -- 当日浏览次数
    SUM(CASE WHEN event_type = 'addtocart' THEN 1 ELSE 0 END)   AS cart_cnt,    -- 当日加购次数
    SUM(CASE WHEN event_type = 'transaction' THEN 1 ELSE 0 END) AS buy_cnt      -- 当日购买次数
FROM dwd_user_behavior
GROUP BY event_date
ORDER BY event_date;

-- -------------------------------------------
-- 3.3 热门商品汇总表 dws_item_hot_summary
-- 按商品聚合，统计每个商品被交互的次数
-- 用于后续做热门商品Top10分析
-- -------------------------------------------
DROP TABLE IF EXISTS dws_item_hot_summary;
CREATE TABLE IF NOT EXISTS dws_item_hot_summary
STORED AS ORC
AS
SELECT
    item_id,
    SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END)        AS view_cnt,    -- 被浏览次数
    SUM(CASE WHEN event_type = 'addtocart' THEN 1 ELSE 0 END)   AS cart_cnt,    -- 被加购次数
    SUM(CASE WHEN event_type = 'transaction' THEN 1 ELSE 0 END) AS buy_cnt,     -- 被购买次数
    COUNT(DISTINCT user_id) AS user_cnt  -- 有多少用户交互过该商品
FROM dwd_user_behavior
GROUP BY item_id;

-- 查看热门商品Top10（按浏览量排序）
SELECT * FROM dws_item_hot_summary
ORDER BY view_cnt DESC
LIMIT 10;

-- -------------------------------------------
-- 3.4 用户类目偏好表 dws_user_category_preference
-- 通过商品属性表获取商品的类目ID
-- 再关联用户行为，统计每个用户对各类目的交互次数
-- 用于后续给用户打"偏好类目"标签
-- -------------------------------------------
DROP TABLE IF EXISTS dws_user_category_preference;
CREATE TABLE IF NOT EXISTS dws_user_category_preference
STORED AS ORC
AS
SELECT
    b.user_id,
    a.value AS category_id,     -- 类目ID
    COUNT(*) AS interact_cnt    -- 交互次数
FROM dwd_user_behavior b
-- 通过商品属性表获取商品对应的类目
JOIN ods_item_properties a
    ON b.item_id = a.itemid
    AND a.property = 'categoryid'   -- 只取类目属性
GROUP BY b.user_id, a.value;

-- 查看类目偏好统计
SELECT category_id, COUNT(DISTINCT user_id) AS user_cnt, SUM(interact_cnt) AS total_cnt
FROM dws_user_category_preference
GROUP BY category_id
ORDER BY total_cnt DESC
LIMIT 10;
