-- ============================================
-- 第4步：创建ADS应用数据层（用户画像）
-- ADS层是最终输出层，生成用户画像标签
-- 包含：活跃度、购买力、转化能力、用户价值、偏好类目
-- ============================================

USE user_profile;

-- -------------------------------------------
-- 4.1 用户偏好类目标签（临时表）
-- 先找出每个用户交互次数最多的类目作为偏好类目
-- -------------------------------------------
DROP TABLE IF EXISTS tmp_user_top_category;
CREATE TABLE IF NOT EXISTS tmp_user_top_category
STORED AS ORC
AS
SELECT user_id, category_id
FROM (
    SELECT
        user_id,
        category_id,
        ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY interact_cnt DESC) AS rn
    FROM dws_user_category_preference
) t
WHERE rn = 1;   -- 只取交互最多的那个类目

-- -------------------------------------------
-- 4.2 最终用户画像表 ads_user_profile
-- 五类标签说明：
--   activity_level:   活跃度标签（高/中/低活跃）
--   purchase_level:   购买力标签（高购买/普通购买/未购买）
--   conversion_level: 转化能力标签（高转化/一般转化/低转化）
--   user_value_level: 用户价值标签（高价值/潜力/普通）
--   preference_category: 偏好类目ID
-- -------------------------------------------
DROP TABLE IF EXISTS ads_user_profile;
CREATE TABLE IF NOT EXISTS ads_user_profile
STORED AS ORC
AS
SELECT
    s.user_id,

    -- === 活跃度标签 ===
    -- 根据活跃天数和浏览次数判断
    CASE
        WHEN s.active_days >= 10 OR s.view_cnt >= 50 THEN '高活跃用户'
        WHEN s.active_days >= 3  OR s.view_cnt >= 10 THEN '中活跃用户'
        ELSE '低活跃用户'
    END AS activity_level,

    -- === 购买力标签 ===
    -- 根据购买次数判断
    CASE
        WHEN s.buy_cnt >= 3 THEN '高购买用户'
        WHEN s.buy_cnt >= 1 THEN '普通购买用户'
        ELSE '未购买用户'
    END AS purchase_level,

    -- === 转化能力标签 ===
    -- 根据购买次数/加购次数的比值判断
    -- 说明：cart_cnt=0时不会除0，CASE会走到ELSE
    CASE
        WHEN s.cart_cnt > 0 AND s.buy_cnt / s.cart_cnt >= 0.5 THEN '高转化用户'
        WHEN s.cart_cnt > 0 AND s.buy_cnt > 0 THEN '一般转化用户'
        ELSE '低转化用户'
    END AS conversion_level,

    -- === 用户价值标签 ===
    -- 综合行为得分和购买次数判断（简化版RFM）
    CASE
        WHEN s.behavior_score >= 100 AND s.buy_cnt >= 2 THEN '高价值用户'
        WHEN s.behavior_score >= 30 THEN '潜力用户'
        ELSE '普通用户'
    END AS user_value_level,

    -- === 偏好类目 ===
    c.category_id AS preference_category,

    -- 标签更新日期
    current_date() AS profile_update_date

FROM dws_user_behavior_summary s
LEFT JOIN tmp_user_top_category c
    ON s.user_id = c.user_id;

-- 清理临时表
DROP TABLE IF EXISTS tmp_user_top_category;

-- ============================================
-- 下面是几个常用的画像分析查询
-- ============================================

-- 查询1：各活跃度等级的用户数量
SELECT activity_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY activity_level;

-- 查询2：各购买力等级的用户数量
SELECT purchase_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY purchase_level;

-- 查询3：各用户价值等级的用户数量
SELECT user_value_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY user_value_level;

-- 查询4：购买力与转化能力的交叉分析
SELECT purchase_level, conversion_level, COUNT(*) AS user_count
FROM ads_user_profile
GROUP BY purchase_level, conversion_level
ORDER BY purchase_level, conversion_level;

-- 查询5：查看画像表数据样例
SELECT * FROM ads_user_profile LIMIT 20;
