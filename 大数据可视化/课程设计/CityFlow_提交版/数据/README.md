# 数据说明

## 1. 包含的数据

`数据/` 下是前端直接使用的 9 个聚合 JSON，已全部内嵌到 `index.htm`：

| 文件 | 内容 | 规模 |
| --- | --- | --- |
| `meta.json` | 总量、站点数、年份/用户/时段标签 | 1 个对象 |
| `insights.json` | 报告洞察卡文案与数值 | 4 条 |
| `stations.json` | 1,887 个规范站点，20 维指标、24h 曲线、Top 目的地 | 1,887 个站点 |
| `flows.json` | 站点对 OD 流量（2019/2023） | 3,616 条 |
| `hex8.json` | 700 m 平顶六边形聚合（低缩放） | 180 个单元 |
| `hex9.json` | 350 m 平顶六边形聚合（高缩放） | 564 个单元 |
| `subway.json` | MTA 地铁入口点 | 1,856 个入口 |
| `boroughs.json` | NYC 五个行政区边界 | 5 个多边形 |
| `time.json` | 小时 × 星期热力、5 月逐日、分区时段 | 2 年 × 2 用户 × 7 × 24 |

## 2. 原始数据

- Citi Bike NYC 2019 全年：**20,518,525** 条行程。
- Citi Bike NYC 2023 年 5 月：**3,446,535** 条行程。
- 合计 **23,965,060** 条。
- MTA 地铁入口：**1,856** 个。
- NYC 行政区：5 个。

原始 CSV 超过 2 GB，未放入压缩包；压缩包提供处理后的聚合数据和完整数据管线。原始数据可从以下公开来源获取：

- Citi Bike System Data：<https://citibikenyc.com/system-data>
- NYC Open Data — Subway Entrances：<https://data.cityofnewyork.us/Transportation/Subway-Entrances/drex-xx56>
- NYC Borough Boundaries：<https://data.cityofnewyork.us/City-Government/Borough-Boundaries/tqmj-j8zm>

## 3. 处理口径

1. 按 150 万行分块读取，保留骑行时长 1–180 分钟的记录。
2. 站点按经纬度做 150 m 一对一匹配；匹配到 873 个原始站点，归并为 1,887 个规范站点。
3. 用平顶六边形（flat-top hexbin）聚合起终点：低缩放 700 m，高缩放 350 m。
4. 每个站点构造 20 维向量：

```text
index = (yearIndex * 2 + userIndex) * 5 + periodIndex

yearIndex:   2019 = 0, 2023 = 1
userIndex:   member = 0, casual = 1
periodIndex: night = 0, am = 1, midday = 2, pm = 3, evening = 4
```

5. 用 20 维向量做 k-means（k=4），得到通勤型、接驳型、休闲型、混合型四类站点。
6. 地铁接驳为“站点到最近地铁入口 ≤300 m”的邻近代理，不是真实换乘记录。

## 4. 已知口径限制

- 2023 年只有 5 月，因此所有“年际对比”均为 **2019 年 5 月 vs 2023 年 5 月**。
- 2019 年站点与 2023 年站点按空间匹配，部分新站 2019 年无数据，图表显示为空曲线。
- 地铁接驳为空间邻近代理，不等同于实际换乘行为。
