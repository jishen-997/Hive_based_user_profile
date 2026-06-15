-- ============================================
-- 导出数据到本地CSV文件（供Python可视化使用）
-- 在终端执行：hive -f export_data.hql
-- 或者直接在hive命令行中执行下面的命令
-- ============================================

USE user_profile;

-- 导出用户画像数据
-- 注意：在终端执行时用以下命令：
-- hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.ads_user_profile" > /tmp/user_profile.csv

-- 导出用户行为汇总数据
-- hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_user_behavior_summary" > /tmp/user_behavior_summary.csv

-- 导出每日行为汇总数据
-- hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_daily_behavior_summary" > /tmp/daily_behavior_summary.csv

-- 导出热门商品数据
-- hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_item_hot_summary" > /tmp/item_hot_summary.csv

-- 导出行为类型分布
-- hive -e "SET hive.cli.print.header=true; SELECT event_type, COUNT(*) AS cnt FROM user_profile.dwd_user_behavior GROUP BY event_type" > /tmp/event_type_dist.csv
