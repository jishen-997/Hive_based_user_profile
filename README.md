# 基于 Hive 数据仓库的用户画像系统

本项目是《大数据编程》课程设计，主题为“基于 Hive 数据仓库的用户画像系统的设计与实现”。项目以 Retailrocket 电商用户行为数据集为实验数据，使用 HDFS 存储原始 CSV 文件，使用 Hive 完成 ODS、DWD、DWS、ADS 分层建模，并通过 Python 生成用户画像与行为分析图表。

## 1. 项目目标

本课程设计围绕电商用户行为数据完成离线用户画像分析，主要目标如下：

- 将原始用户行为、商品属性、类目树数据上传到 HDFS。
- 使用 Hive 建立数据仓库分层模型。
- 对用户行为数据进行清洗、标准化和聚合统计。
- 构建用户活跃度、购买力、转化能力、用户价值、偏好类目等画像标签。
- 导出分析结果为 CSV，并使用 Python 生成可视化图表。
- 形成课程设计报告、核心代码、实验截图和结果图表等交付物。

## 2. 技术栈

| 模块       | 技术                       | 作用                              |
| ---------- | -------------------------- | --------------------------------- |
| 分布式存储 | Hadoop HDFS                | 存放原始 CSV 数据                 |
| 数据仓库   | Apache Hive                | 建表、清洗、聚合、画像标签生成    |
| 查询语言   | HiveQL                     | 编写 ODS-DWD-DWS-ADS 分层处理脚本 |
| 数据导出   | Hive CLI / Shell           | 将 Hive 表结果导出为 CSV          |
| 可视化     | Python、Pandas、Matplotlib | 生成用户画像与行为分析图表        |
| 实验环境   | Ubuntu、JDK、Hadoop、Hive  | 运行大数据处理流程                |

## 3. 项目结构

```text
.
├── README.md
├── 基于Hive数据仓库的用户画像系统设计规划.md
├── 20233001585_吴极_基于Hive数据仓库的用户画像系统的设计与实现.docx
├── 大数据编程课程设计要求和选题汇总 docx.docx
├── 论文排版打印格式.doc
├── 封面.docx
├── content
│   ├── data
│   │   ├── raw
│   │   │   ├── events.csv
│   │   │   ├── item_properties_part1.csv
│   │   │   ├── item_properties_part2.csv
│   │   │   └── category_tree.csv
│   │   ├── user_profile.csv
│   │   ├── user_behavior_summary.csv
│   │   ├── daily_behavior_summary.csv
│   │   ├── item_hot_summary.csv
│   │   └── hourly_behavior.csv
│   ├── scripts
│   │   ├── upload_to_hdfs.sh
│   │   ├── 01_create_ods_tables.hql
│   │   ├── 02_create_dwd_tables.hql
│   │   ├── 03_create_dws_tables.hql
│   │   ├── 04_create_ads_tables.hql
│   │   ├── 05_query_analysis.hql
│   │   ├── export_csv.sh
│   │   ├── export_data.hql
│   │   ├── visualization.py
│   │   └── README.md
│   ├── output_charts
│   │   ├── 1_活跃度分布.png
│   │   ├── 2_购买力分布.png
│   │   ├── 3_用户价值分布.png
│   │   ├── 4_转化能力分布.png
│   │   ├── 5_行为总量对比.png
│   │   ├── 6_每日行为趋势.png
│   │   ├── 7_时段行为分布.png
│   │   ├── 8_热门商品Top10.png
│   │   └── 9_用户偏好类目Top10.png
│   └── 截图
│       └── 实验过程截图
└── output_charts
```

## 4. 数据集说明

项目使用 Kaggle 的 Retailrocket recommender system dataset。该数据集包含真实电商平台中的用户浏览、加购、购买行为，适合用于用户画像、商品分析和推荐系统相关实验。

| 文件                        | 含义               | 主要字段                                                     |
| --------------------------- | ------------------ | ------------------------------------------------------------ |
| `events.csv`                | 用户行为事件表     | `timestamp`、`visitorid`、`event`、`itemid`、`transactionid` |
| `item_properties_part1.csv` | 商品属性表第一部分 | `timestamp`、`itemid`、`property`、`value`                   |
| `item_properties_part2.csv` | 商品属性表第二部分 | `timestamp`、`itemid`、`property`、`value`                   |
| `category_tree.csv`         | 商品类目树表       | `categoryid`、`parentid`                                     |

原始数据建议放在：

```text
content/data/raw/
```

如果直接使用 `content/scripts/upload_to_hdfs.sh`，需要确认脚本中的 `LOCAL_DATA_DIR` 指向原始数据目录。当前项目的原始数据在 `content/data/raw` 下，运行前可将脚本中的路径调整为：

```bash
LOCAL_DATA_DIR="../data/raw"
```

## 5. 数据仓库分层设计

项目采用 ODS、DWD、DWS、ADS 四层数据仓库模型。

| 层级 | 表名                           | 作用                                           |
| ---- | ------------------------------ | ---------------------------------------------- |
| ODS  | `ods_events`                   | 保存原始用户行为数据                           |
| ODS  | `ods_item_properties`          | 保存商品属性数据                               |
| ODS  | `ods_category_tree`            | 保存商品类目树数据                             |
| DWD  | `dwd_user_behavior`            | 清洗用户行为明细，转换时间字段，过滤异常数据   |
| DWS  | `dws_user_behavior_summary`    | 按用户汇总浏览、加购、购买、活跃天数和行为得分 |
| DWS  | `dws_daily_behavior_summary`   | 按日期统计整体行为趋势                         |
| DWS  | `dws_item_hot_summary`         | 按商品统计热门商品指标                         |
| DWS  | `dws_user_category_preference` | 按用户和类目统计偏好数据                       |
| ADS  | `ads_user_profile`             | 生成最终用户画像宽表                           |

最终画像表 `ads_user_profile` 包含以下核心标签：

- `activity_level`：活跃度标签。
- `purchase_level`：购买力标签。
- `conversion_level`：转化能力标签。
- `user_value_level`：用户价值标签。
- `preference_category`：偏好类目。
- `profile_update_date`：画像更新时间。

## 6. 环境要求

运行完整实验流程前，需要准备以下环境：

| 软件        | 建议版本                        |
| ----------- | ------------------------------- |
| JDK         | 8 或 11                         |
| Hadoop      | 3.x                             |
| Hive        | 3.x                             |
| MySQL       | 5.7 或 8.0，用于 Hive Metastore |
| Python      | 3.8+                            |
| Python 依赖 | `pandas`、`matplotlib`          |

Python 依赖安装示例：

```bash
pip install pandas matplotlib
```

如果可视化图表中的中文显示为方框，需要安装中文字体，例如文泉驿字体，并检查 `content/scripts/visualization.py` 中的字体路径。

## 7. 快速运行

### 7.1 启动 Hadoop 和 Hive

```bash
start-dfs.sh
start-yarn.sh
hive
```

如果使用本地伪分布式环境，需要先确认 HDFS、YARN、Hive Metastore 等服务已经正常启动。

### 7.2 上传原始数据到 HDFS

进入脚本目录：

```bash
cd content/scripts
```

确认 `upload_to_hdfs.sh` 中的 `LOCAL_DATA_DIR` 指向原始 CSV 所在目录，然后执行：

```bash
bash upload_to_hdfs.sh
```

脚本会创建以下 HDFS 目录，并上传原始数据：

```text
/user/hive/warehouse/user_profile/ods/events
/user/hive/warehouse/user_profile/ods/item_properties
/user/hive/warehouse/user_profile/ods/category_tree
```

### 7.3 创建 Hive 分层表

按顺序执行 HiveQL 脚本：

```bash
hive -f 01_create_ods_tables.hql
hive -f 02_create_dwd_tables.hql
hive -f 03_create_dws_tables.hql
hive -f 04_create_ads_tables.hql
```

如需查看画像统计与报告截图用查询结果，可继续执行：

```bash
hive -f 05_query_analysis.hql
```

### 7.4 导出 CSV 结果

建议回到 `content` 目录执行导出脚本，这样 CSV 会输出到 `content/data`，与可视化脚本默认读取路径一致。

```bash
cd ..
bash scripts/export_csv.sh
```

导出的主要文件包括：

```text
content/data/user_profile.csv
content/data/user_behavior_summary.csv
content/data/daily_behavior_summary.csv
content/data/item_hot_summary.csv
content/data/hourly_behavior.csv
```

### 7.5 生成可视化图表

继续在 `content` 目录下执行：

```bash
python scripts/visualization.py
```

图表会输出到：

```text
content/output_charts/
```

## 8. 脚本说明

| 脚本                                       | 作用                              | 运行方式                           |
| ------------------------------------------ | --------------------------------- | ---------------------------------- |
| `content/scripts/upload_to_hdfs.sh`        | 创建 HDFS 目录并上传原始 CSV 数据 | `bash upload_to_hdfs.sh`           |
| `content/scripts/01_create_ods_tables.hql` | 创建 ODS 原始数据层外部表         | `hive -f 01_create_ods_tables.hql` |
| `content/scripts/02_create_dwd_tables.hql` | 创建 DWD 清洗明细层               | `hive -f 02_create_dwd_tables.hql` |
| `content/scripts/03_create_dws_tables.hql` | 创建 DWS 汇总统计层               | `hive -f 03_create_dws_tables.hql` |
| `content/scripts/04_create_ads_tables.hql` | 创建 ADS 用户画像层               | `hive -f 04_create_ads_tables.hql` |
| `content/scripts/05_query_analysis.hql`    | 执行画像分析查询                  | `hive -f 05_query_analysis.hql`    |
| `content/scripts/export_csv.sh`            | 导出 Hive 表为 CSV                | `bash scripts/export_csv.sh`       |
| `content/scripts/visualization.py`         | 读取 CSV 并生成可视化图表         | `python scripts/visualization.py`  |

## 9. 输出结果

运行完整流程后，可以得到以下结果：

- HDFS 中的原始数据目录。
- Hive 数据库 `user_profile`。
- ODS、DWD、DWS、ADS 四层数据表。
- 用户画像宽表 `ads_user_profile`。
- 用户行为汇总、每日行为汇总、热门商品汇总、小时行为分布等 CSV 文件。
- 用户活跃度、购买力、价值等级、转化能力、行为趋势、热门商品和偏好类目图表。

## 10. 可视化图表

当前项目已生成 9 张图表，位于 `content/output_charts`：

| 图表                      | 内容                     |
| ------------------------- | ------------------------ |
| `1_活跃度分布.png`        | 用户活跃度分布           |
| `2_购买力分布.png`        | 用户购买力分布           |
| `3_用户价值分布.png`      | 用户价值等级分布         |
| `4_转化能力分布.png`      | 用户转化能力分布         |
| `5_行为总量对比.png`      | 浏览、加购、购买总量对比 |
| `6_每日行为趋势.png`      | 每日用户行为变化趋势     |
| `7_时段行为分布.png`      | 0-23 点各时段行为分布    |
| `8_热门商品Top10.png`     | 热门商品 Top10           |
| `9_用户偏好类目Top10.png` | 用户偏好类目 Top10       |

## 11. 常见问题

### 11.1 Hive 表查询不到数据

优先检查 HDFS 路径是否与 ODS 建表脚本中的 `LOCATION` 一致：

```text
/user/hive/warehouse/user_profile/ods/events
/user/hive/warehouse/user_profile/ods/item_properties
/user/hive/warehouse/user_profile/ods/category_tree
```

如果路径正确，再检查 CSV 是否包含表头，以及 `TBLPROPERTIES ("skip.header.line.count"="1")` 是否生效。

### 11.2 上传脚本找不到 CSV 文件

检查 `content/scripts/upload_to_hdfs.sh` 中的 `LOCAL_DATA_DIR`。如果原始数据放在 `content/data/raw`，则从 `content/scripts` 目录执行脚本时应使用：

```bash
LOCAL_DATA_DIR="../data/raw"
```

### 11.3 Python 可视化脚本找不到 CSV

`visualization.py` 默认读取当前工作目录下的 `./data`。建议在 `content` 目录执行：

```bash
python scripts/visualization.py
```

不要在 `content/scripts` 目录直接执行 `python visualization.py`，否则脚本会去 `content/scripts/data` 中查找 CSV。

### 11.4 中文字体显示异常

检查系统是否安装中文字体：

```bash
fc-list :lang=zh
```

如果没有可用字体，可以安装文泉驿字体，并在 `visualization.py` 中调整 `my_font` 的字体文件路径。

## 12. 课程设计交付物

本项目包含以下课程设计交付内容：

- 课程设计报告：`20233001585_吴极_基于Hive数据仓库的用户画像系统的设计与实现.docx`
- 项目设计规划：`基于Hive数据仓库的用户画像系统设计规划.md`
- Hive 分层建模与分析脚本：`content/scripts/*.hql`
- 数据上传、导出和可视化脚本：`content/scripts/*.sh`、`content/scripts/visualization.py`
- 原始数据与导出结果：`content/data`
- 可视化图表：`content/output_charts`
- 实验过程截图：`content/截图`

## 13. 项目总结

本课程设计完成了从原始电商行为数据到用户画像结果的完整离线分析流程。系统通过 Hive 数据仓库分层思想，将原始数据逐步加工为明细数据、汇总指标和画像标签，并使用 Python 对分析结果进行可视化展示。项目能够体现大数据课程中的 HDFS 存储、Hive 建模、HiveQL 查询、离线批处理分析和结果展示等核心内容。
# Hive_based_user_profile
# Hive_based_user_profile
