#!/bin/bash
# ============================================
# 数据上传脚本：将本地CSV文件上传到HDFS
# 使用方法：bash upload_to_hdfs.sh
# ============================================

# 项目在HDFS上的根目录
HDFS_BASE="/user/hive/warehouse/user_profile"

echo "====== 开始创建HDFS目录 ======"

# 创建ODS层数据目录
hdfs dfs -mkdir -p ${HDFS_BASE}/ods/events
hdfs dfs -mkdir -p ${HDFS_BASE}/ods/item_properties
hdfs dfs -mkdir -p ${HDFS_BASE}/ods/category_tree

echo "====== HDFS目录创建完成 ======"

# 数据文件所在本地目录（根据实际情况修改）
LOCAL_DATA_DIR="../data/raw"

echo "====== 开始上传数据文件 ======"

# 上传 events.csv（用户行为事件表，约90MB）
echo "正在上传 events.csv ..."
hdfs dfs -put -f ${LOCAL_DATA_DIR}/events.csv ${HDFS_BASE}/ods/events/
echo "events.csv 上传完成"

# 上传 item_properties_part1.csv（商品属性表第一部分）
echo "正在上传 item_properties_part1.csv ..."
hdfs dfs -put -f ${LOCAL_DATA_DIR}/item_properties_part1.csv ${HDFS_BASE}/ods/item_properties/
echo "item_properties_part1.csv 上传完成"

# 上传 item_properties_part2.csv（商品属性表第二部分）
echo "正在上传 item_properties_part2.csv ..."
hdfs dfs -put -f ${LOCAL_DATA_DIR}/item_properties_part2.csv ${HDFS_BASE}/ods/item_properties/
echo "item_properties_part2.csv 上传完成"

# 上传 category_tree.csv（类目树表）
echo "正在上传 category_tree.csv ..."
hdfs dfs -put -f ${LOCAL_DATA_DIR}/category_tree.csv ${HDFS_BASE}/ods/category_tree/
echo "category_tree.csv 上传完成"

echo "====== 所有文件上传完成 ======"

# 验证上传结果
echo ""
echo "====== 验证HDFS文件 ======"
echo "--- events ---"
hdfs dfs -ls ${HDFS_BASE}/ods/events/
echo "--- item_properties ---"
hdfs dfs -ls ${HDFS_BASE}/ods/item_properties/
echo "--- category_tree ---"
hdfs dfs -ls ${HDFS_BASE}/ods/category_tree/

echo ""
echo "====== 数据上传全部完成 ======"
