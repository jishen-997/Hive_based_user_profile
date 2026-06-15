# 基于Hive数据仓库的用户画像系统 - 脚本使用说明

## 文件清单

| 文件 | 作用 | 运行方式 |
|---|---|---|
| `upload_to_hdfs.sh` | 上传CSV数据到HDFS | `bash upload_to_hdfs.sh` |
| `01_create_ods_tables.hql` | 创建ODS原始数据层 | `hive -f 01_create_ods_tables.hql` |
| `02_create_dwd_tables.hql` | 创建DWD明细数据层（数据清洗） | `hive -f 02_create_dwd_tables.hql` |
| `03_create_dws_tables.hql` | 创建DWS汇总数据层 | `hive -f 03_create_dws_tables.hql` |
| `04_create_ads_tables.hql` | 创建ADS用户画像层 | `hive -f 04_create_ads_tables.hql` |
| `05_query_analysis.hql` | 画像分析查询（报告截图用） | `hive -f 05_query_analysis.hql` |
| `export_csv.sh` | 一键导出CSV供可视化使用 | `bash export_csv.sh` |
| `visualization.py` | Python可视化脚本 | `python visualization.py` |

## 运行顺序

```
第1步：上传数据到HDFS
  bash upload_to_hdfs.sh

第2步：创建ODS层（原始数据层）
  hive -f 01_create_ods_tables.hql

第3步：创建DWD层（数据清洗）
  hive -f 02_create_dwd_tables.hql

第4步：创建DWS层（数据汇总）
  hive -f 03_create_dws_tables.hql

第5步：创建ADS层（用户画像）
  hive -f 04_create_ads_tables.hql

第6步：运行分析查询（可选，用于截图）
  hive -f 05_query_analysis.hql

第7步：导出CSV数据
  bash export_csv.sh

第8步：生成可视化图表
  python visualization.py
```

## 环境配置

运行前需确保以下环境变量已配置（添加到 `~/.bashrc`）：

```bash
# Java
export JAVA_HOME=/home/wuji/jdk1.8.0_371
export JRE_HOME=${JAVA_HOME}/jre
export CLASSPATH=.:${JAVA_HOME}/lib:${JRE_HOME}/lib
export PATH=${JAVA_HOME}/bin:$PATH

# Hadoop
export HADOOP_HOME=/home/wuji/bigdata/hadoop
export PATH=$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH
export HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop

# Hive
export HIVE_HOME=/home/wuji/bigdata/hive
export PATH=$HIVE_HOME/bin:$PATH

# Spark（可选）
export SPARK_HOME=/home/wuji/spark
export PATH=$SPARK_HOME/bin:$SPARK_HOME/sbin:$PATH
```

配置后执行 `source ~/.bashrc` 使环境变量生效。

## 注意事项

1. 运行前确保 Hadoop 和 Hive 服务已启动（`start-dfs.sh`、`start-yarn.sh`）
2. 数据文件路径需根据实际情况修改 `upload_to_hdfs.sh` 中的 `LOCAL_DATA_DIR`
3. Python可视化需要安装依赖：`pip install matplotlib pandas`
4. 如果中文字体显示方框，用 `fc-list :lang=zh` 查看系统已安装的中文字体，修改 `visualization.py` 中的字体设置
