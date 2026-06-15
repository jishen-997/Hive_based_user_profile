# -*- coding: utf-8 -*-
"""
用户画像可视化脚本
功能：读取Hive导出的CSV数据，生成用户画像相关图表
环境：Python 3.8+，需要安装 matplotlib 和 pandas
安装依赖：pip install matplotlib pandas
运行方式：python visualization.py
"""

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib
import matplotlib.font_manager as fm
import os

# ==========================================
# 1. 字体全局与局部配置
# ==========================================
# 定义绝对路径字体对象（最稳妥的方式）
my_font = fm.FontProperties(fname='/usr/share/fonts/truetype/wqy/wqy-microhei.ttc')

# 全局配置兜底（解决部分默认文本乱码）
plt.rcParams['font.sans-serif'] = ['WenQuanYi Micro Hei', 'SimHei', 'DejaVu Sans']
plt.rcParams['axes.unicode_minus'] = False  # 解决负号 '-' 显示为方块的问题

# 图片保存目录
OUTPUT_DIR = "./output_charts"
os.makedirs(OUTPUT_DIR, exist_ok=True)


def load_data(file_path):
    """加载CSV数据文件"""
    if not os.path.exists(file_path):
        print(f"[警告] 文件不存在: {file_path}")
        return None

    # 1. 尝试用制表符读取，如果列数只有1列，说明是逗号分隔的，退回用逗号读取
    df = pd.read_csv(file_path, sep='\t')
    if df.shape[1] <= 1:
        df = pd.read_csv(file_path)

    # 2. 清理列名：自动去除 "ads_user_profile." 这样的表名前缀，并去除首尾空格
    df.columns = [col.split('.')[-1].strip() for col in df.columns]

    return df


def chart1_activity_level(df):
    """图表1：用户活跃度分布饼图"""
    activity_counts = df['activity_level'].value_counts()

    plt.figure(figsize=(9, 6))
    colors = ['#ff6b6b', '#feca57', '#48dbfb', '#1dd1a1', '#5f27cd']

    wedges, texts, autotexts = plt.pie(
        activity_counts.values,
        labels=None,                 # 不在饼图外直接显示文字
        autopct='%1.1f%%',
        colors=colors[:len(activity_counts)],
        startangle=90,
        pctdistance=0.72,             # 百分比往里面放一点
        textprops={'fontsize': 11}
    )

    plt.setp(autotexts, fontproperties=my_font)

    # 分类名称放到右侧图例，避免文字重叠
    plt.legend(
        wedges,
        activity_counts.index,
        title='活跃度等级',
        loc='center left',
        bbox_to_anchor=(1.02, 0.5),
        prop=my_font
    )

    plt.title('用户活跃度分布', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/1_活跃度分布.png', dpi=150, bbox_inches='tight')
    plt.close()
    print("图表1：用户活跃度分布 - 已生成")


def chart2_purchase_level(df):
    """图表2：用户购买力分布柱状图"""
    purchase_counts = df['purchase_level'].value_counts()

    plt.figure(figsize=(8, 6))
    bars = plt.bar(
        purchase_counts.index,
        purchase_counts.values,
        color=['#ff6b6b', '#feca57', '#48dbfb'],
        edgecolor='white'
    )
    # 在柱子上方显示数值
    for bar, val in zip(bars, purchase_counts.values):
        plt.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 50,
                 str(val), ha='center', fontsize=11, fontproperties=my_font)

    plt.title('用户购买力分布', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xlabel('购买力等级', fontproperties=my_font, fontsize=12)
    plt.ylabel('用户数量', fontproperties=my_font, fontsize=12)
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/2_购买力分布.png', dpi=150)
    plt.close()
    print("图表2：用户购买力分布 - 已生成")


def chart3_user_value(df):
    """图表3：用户价值等级占比饼图"""
    value_counts = df['user_value_level'].value_counts()

    plt.figure(figsize=(9, 6))
    colors = ['#ff6b6b', '#feca57', '#48dbfb', '#1dd1a1', '#5f27cd']

    wedges, texts, autotexts = plt.pie(
        value_counts.values,
        labels=None,                 # 不直接显示分类文字
        autopct='%1.1f%%',
        colors=colors[:len(value_counts)],
        startangle=90,
        pctdistance=0.72,
        textprops={'fontsize': 11}
    )

    plt.setp(autotexts, fontproperties=my_font)

    plt.legend(
        wedges,
        value_counts.index,
        title='价值等级',
        loc='center left',
        bbox_to_anchor=(1.02, 0.5),
        prop=my_font
    )

    plt.title('用户价值等级分布', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/3_用户价值分布.png', dpi=150, bbox_inches='tight')
    plt.close()
    print("图表3：用户价值等级分布 - 已生成")


def chart4_conversion_level(df):
    """图表4：转化能力分布柱状图"""
    conv_counts = df['conversion_level'].value_counts()

    plt.figure(figsize=(8, 6))
    bars = plt.bar(
        conv_counts.index,
        conv_counts.values,
        color=['#2ed573', '#feca57', '#ff4757'],
        edgecolor='white'
    )
    for bar, val in zip(bars, conv_counts.values):
        plt.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 50,
                 str(val), ha='center', fontsize=11, fontproperties=my_font)

    plt.title('用户转化能力分布', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xlabel('转化等级', fontproperties=my_font, fontsize=12)
    plt.ylabel('用户数量', fontproperties=my_font, fontsize=12)
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/4_转化能力分布.png', dpi=150)
    plt.close()
    print("图表4：转化能力分布 - 已生成")


def chart5_behavior_comparison(df_summary):
    """图表5：浏览、加购、购买行为总量对比柱状图"""
    if df_summary is None:
        return

    total_view = df_summary['view_cnt'].sum()
    total_cart = df_summary['cart_cnt'].sum()
    total_buy = df_summary['buy_cnt'].sum()

    plt.figure(figsize=(8, 6))
    labels = ['浏览(view)', '加购(addtocart)', '购买(transaction)']
    values = [total_view, total_cart, total_buy]
    colors = ['#48dbfb', '#feca57', '#2ed573']

    bars = plt.bar(labels, values, color=colors, edgecolor='white')
    for bar, val in zip(bars, values):
        plt.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 1000,
                 f'{val:,}', ha='center', fontsize=11, fontproperties=my_font)

    plt.title('用户行为总量对比', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.ylabel('行为次数', fontproperties=my_font, fontsize=12)
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/5_行为总量对比.png', dpi=150)
    plt.close()
    print("图表5：行为总量对比 - 已生成")


def chart6_daily_trend(df_daily):
    """图表6：每日用户行为趋势折线图"""
    if df_daily is None:
        return

    df_plot = df_daily.head(30).copy()
    df_plot['event_date'] = pd.to_datetime(df_plot['event_date'])

    fig, ax1 = plt.subplots(figsize=(12, 6))

    ax1.plot(df_plot['event_date'], df_plot['view_cnt'], 'b-', label='浏览', linewidth=1.5)
    ax1.plot(df_plot['event_date'], df_plot['cart_cnt'], 'y-', label='加购', linewidth=1.5)
    ax1.plot(df_plot['event_date'], df_plot['buy_cnt'], 'g-', label='购买', linewidth=1.5)
    ax1.set_xlabel('日期', fontproperties=my_font, fontsize=12)
    ax1.set_ylabel('行为次数', fontproperties=my_font, fontsize=12)
    ax1.legend(loc='upper left', fontsize=10, prop=my_font)  # 图例字体

    ax2 = ax1.twinx()
    ax2.bar(df_plot['event_date'], df_plot['active_user_cnt'], alpha=0.2, color='gray', label='活跃用户数')
    ax2.set_ylabel('活跃用户数', fontproperties=my_font, fontsize=12)
    ax2.legend(loc='upper right', fontsize=10, prop=my_font)  # 图例字体

    plt.title('每日用户行为趋势', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xticks(rotation=45)
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/6_每日行为趋势.png', dpi=150)
    plt.close()
    print("图表6：每日行为趋势 - 已生成")


def chart7_hourly_distribution(df_hourly):
    """图表7：按小时的用户行为分布"""
    if df_hourly is None:
        return

    plt.figure(figsize=(10, 6))
    x = df_hourly['event_hour']
    width = 0.25

    plt.bar(x - width, df_hourly['view_cnt'], width, label='浏览', color='#48dbfb')
    plt.bar(x, df_hourly['cart_cnt'], width, label='加购', color='#feca57')
    plt.bar(x + width, df_hourly['buy_cnt'], width, label='购买', color='#2ed573')

    plt.title('各时段用户行为分布', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xlabel('小时（0-23）', fontproperties=my_font, fontsize=12)
    plt.ylabel('行为次数', fontproperties=my_font, fontsize=12)
    plt.xticks(range(0, 24))
    plt.legend(fontsize=10, prop=my_font)  # 图例字体
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/7_时段行为分布.png', dpi=150)
    plt.close()
    print("图表7：时段行为分布 - 已生成")


def chart8_top_items(df_items):
    """图表8：热门商品Top10柱状图"""
    if df_items is None:
        return

    top10 = df_items.nlargest(10, 'view_cnt')

    plt.figure(figsize=(10, 6))
    x_labels = [str(int(i)) for i in top10['item_id']]

    plt.barh(x_labels, top10['view_cnt'], color='#48dbfb', label='浏览')
    plt.barh(x_labels, top10['cart_cnt'], color='#feca57', label='加购')
    plt.barh(x_labels, top10['buy_cnt'], color='#2ed573', label='购买')

    plt.title('热门商品Top10（按浏览量）', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xlabel('次数', fontproperties=my_font, fontsize=12)
    plt.ylabel('商品ID', fontproperties=my_font, fontsize=12)
    plt.legend(fontsize=10, prop=my_font)  # 图例字体
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/8_热门商品Top10.png', dpi=150)
    plt.close()
    print("图表8：热门商品Top10 - 已生成")

def chart9_preference_category(df):
    """图表9：用户偏好类目Top10柱状图"""
    if df is None:
        return

    if 'preference_category' not in df.columns:
        print("[警告] 缺少 preference_category 字段，跳过图表9")
        return

    category_series = df['preference_category'].astype(str).str.strip()
    invalid_values = {'', 'NULL', 'None', '\\N', 'nan'}
    category_series = category_series[~category_series.isin(invalid_values)]

    if category_series.empty:
        print("[警告] preference_category 全为空，跳过图表9")
        return

    top10 = category_series.value_counts().head(10).sort_values()

    plt.figure(figsize=(10, 6))
    bars = plt.barh(top10.index, top10.values, color='#70a1ff', edgecolor='white')
    max_value = top10.values.max()
    for bar, val in zip(bars, top10.values):
        plt.text(
            bar.get_width() + max_value * 0.01,
            bar.get_y() + bar.get_height() / 2,
            f'{val:,}',
            va='center',
            fontsize=10,
            fontproperties=my_font
        )

    plt.title('用户偏好类目Top10', fontproperties=my_font, fontsize=16, fontweight='bold')
    plt.xlabel('用户数量', fontproperties=my_font, fontsize=12)
    plt.ylabel('偏好类目ID', fontproperties=my_font, fontsize=12)
    plt.tight_layout()
    plt.savefig(f'{OUTPUT_DIR}/9_用户偏好类目Top10.png', dpi=150)
    plt.close()
    print("图表9：用户偏好类目Top10 - 已生成")

# ============================================
# 主程序入口
# ============================================
if __name__ == '__main__':
    print("=" * 50)
    print("  用户画像可视化程序启动")
    print("=" * 50)

    PROFILE_FILE = './data/user_profile.csv'
    SUMMARY_FILE = './data/user_behavior_summary.csv'
    DAILY_FILE = './data/daily_behavior_summary.csv'
    ITEM_FILE = './data/item_hot_summary.csv'
    HOURLY_FILE = './data/hourly_behavior.csv'

    df_profile = load_data(PROFILE_FILE)
    df_summary = load_data(SUMMARY_FILE)
    df_daily = load_data(DAILY_FILE)
    df_items = load_data(ITEM_FILE)
    df_hourly = load_data(HOURLY_FILE)

    if df_profile is not None:
        chart1_activity_level(df_profile)
        chart2_purchase_level(df_profile)
        chart3_user_value(df_profile)
        chart4_conversion_level(df_profile)
        chart9_preference_category(df_profile)

    chart5_behavior_comparison(df_summary)
    chart6_daily_trend(df_daily)
    chart7_hourly_distribution(df_hourly)
    chart8_top_items(df_items)

    print("=" * 50)
    print(f"  图表已保存到 {OUTPUT_DIR} 目录")
    print("=" * 50)
