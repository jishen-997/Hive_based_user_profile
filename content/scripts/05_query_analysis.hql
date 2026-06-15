-- ============================================
-- 第5步：画像分析查询
-- 这些查询用于生成报告中的分析结果和截图
-- 每个查询都可以单独运行
-- ============================================

USE user_profile;

-- ============================================
-- 5.1 用户画像总览
-- ============================================

-- 各活跃度等级用户数
SELECT activity_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY activity_level
ORDER BY user_count DESC;

-- 各购买力等级用户数
SELECT purchase_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY purchase_level
ORDER BY user_count DESC;

-- 各转化能力等级用户数
SELECT conversion_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY conversion_level
ORDER BY user_count DESC;

-- 各用户价值等级用户数
SELECT user_value_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY user_value_level
ORDER BY user_count DESC;

-- ============================================
-- 5.2 交叉分析
-- ============================================

-- 购买力 × 转化能力 交叉表
SELECT purchase_level, conversion_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY purchase_level, conversion_level
ORDER BY purchase_level, conversion_level;

-- 活跃度 × 用户价值 交叉表
SELECT activity_level, user_value_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY activity_level, user_value_level
ORDER BY activity_level, user_value_level;

-- ============================================
-- 5.3 用户行为整体统计
-- ============================================

-- 行为类型分布
SELECT
    event_type,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM dwd_user_behavior
GROUP BY event_type
ORDER BY cnt DESC;

-- ============================================
-- 5.4 时间维度分析
-- ============================================

-- 每日行为趋势（取前30天展示）
SELECT
    event_date,
    active_user_cnt,
    view_cnt,
    cart_cnt,
    buy_cnt
FROM dws_daily_behavior_summary
ORDER BY event_date
LIMIT 30;

-- 按小时分布的用户行为（哪个时段用户最活跃）
SELECT
    event_hour,
    COUNT(*) AS total_events,
    SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS view_cnt,
    SUM(CASE WHEN event_type = 'addtocart' THEN 1 ELSE 0 END) AS cart_cnt,
    SUM(CASE WHEN event_type = 'transaction' THEN 1 ELSE 0 END) AS buy_cnt
FROM dwd_user_behavior
GROUP BY event_hour
ORDER BY event_hour;

-- ============================================
-- 5.5 热门商品分析
-- ============================================

-- 浏览量Top10商品
SELECT item_id, view_cnt, cart_cnt, buy_cnt, user_cnt
FROM dws_item_hot_summary
ORDER BY view_cnt DESC
LIMIT 10;

-- 购买量Top10商品
SELECT item_id, view_cnt, cart_cnt, buy_cnt, user_cnt
FROM dws_item_hot_summary
WHERE buy_cnt > 0
ORDER BY buy_cnt DESC
LIMIT 10;

-- ============================================
-- 5.6 导出画像结果到本地（供Python可视化使用）
-- 在Hive命令行中执行以下命令：
-- hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.ads_user_profile" > /tmp/user_profile.csv
-- ============================================
