#!/bin/bash
# ============================================
# 一键导出Hive数据到CSV（供Python可视化使用）
# 使用方法：bash export_csv.sh
# 前提：Hive服务已启动，用户画像表已生成
# ============================================

# 创建输出目录
mkdir -p ./data

echo "====== 开始导出数据 ======"

# 导出用户画像表
echo "正在导出 user_profile.csv ..."
hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.ads_user_profile" > ./data/user_profile.csv
echo "user_profile.csv 导出完成"

# 导出用户行为汇总表
echo "正在导出 user_behavior_summary.csv ..."
hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_user_behavior_summary" > ./data/user_behavior_summary.csv
echo "user_behavior_summary.csv 导出完成"

# 导出每日行为汇总表
echo "正在导出 daily_behavior_summary.csv ..."
hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_daily_behavior_summary" > ./data/daily_behavior_summary.csv
echo "daily_behavior_summary.csv 导出完成"

# 导出热门商品表
echo "正在导出 item_hot_summary.csv ..."
hive -e "SET hive.cli.print.header=true; SELECT * FROM user_profile.dws_item_hot_summary" > ./data/item_hot_summary.csv
echo "item_hot_summary.csv 导出完成"

# 导出按小时行为分布（这个查询比较大，单独执行）
echo "正在导出 hourly_behavior.csv ..."
hive -e "
SET hive.cli.print.header=true;
SELECT
    event_hour,
    COUNT(*) AS total_events,
    SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS view_cnt,
    SUM(CASE WHEN event_type = 'addtocart' THEN 1 ELSE 0 END) AS cart_cnt,
    SUM(CASE WHEN event_type = 'transaction' THEN 1 ELSE 0 END) AS buy_cnt
FROM user_profile.dwd_user_behavior
GROUP BY event_hour
ORDER BY event_hour
" > ./data/hourly_behavior.csv
echo "hourly_behavior.csv 导出完成"

echo ""
echo "====== 所有数据导出完成 ======"
echo "CSV文件保存在 ./data/ 目录下"
ls -lh ./data/
