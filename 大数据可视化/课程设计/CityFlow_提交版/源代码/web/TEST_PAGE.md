# ③ 可运行交互测试页面

## 入口

主应用：<http://127.0.0.1:5178/>  
测试页：<http://127.0.0.1:5178/#/lab>

如果服务未启动，在项目根目录执行：

```bash
python -m http.server 5178 --directory web/dist
```

开发模式：

```bash
cd web
npm install
npm run dev
```

## 页面结构（7 个区域）

1. **01 MapView**：地图、六边形、站点、地铁、OD 弧线；点击与悬浮回调。
2. **02 受控参数**：年份、时段、用户、选中站点、图层开关、重置、模拟空数据。
3. **03 TimePanel**：小时 × 星期热力图；点击格子切换全局时段。
4. **04 Event Log**：记录 `setYear`、`setUser`、`onSelect`、`onPeriod`、`emptyData` 等回调。
5. **05 ScatterPanel**：站点画像散点；点击联动选中站点。
6. **06 FlowPanel**：OD 走廊；点击定位起点。
7. **07 边界用例**：空数据、未选中、2019-only / 2023-only、窗口缩放。

## 验收记录

自动化脚本：`web/scripts/test_lab.mjs`（Playwright Core + 无头 Edge）。

| 检查项 | 结果 |
| --- | --- |
| 页面标题 | `CityFlow · 城市骑行脉搏` |
| 组件卡片数 | 7 |
| 地图 canvas | 1 |
| FPS 面板 | 约 120–160（无头浏览器） |
| 点击 2023 后事件日志 | 出现 `setYear(2023)` |
| 点击“模拟空数据”后 props | `empty: true` |
| 空数据时 MapLibre 错误 | 0 |
| 点击“恢复数据” | 恢复 `empty: false` |
| 控制台错误 | 0 |

空数据状态截图：[`assets/lab-empty.png`](../../assets/lab-empty.png)  
正常状态截图：[`assets/lab-normal.png`](../../assets/lab-normal.png)

## 手工测试清单

- [x] 切换年份 / 时段 / 用户，地图、热力图、散点同步更新。
- [x] 开关六边形、地铁站、OD 弧线，图层显隐正确。
- [x] 点击地图站点或 Top 站点列表，右侧详情与 OD 弧线联动。
- [x] 点击热力格，全局时段切换到对应桶。
- [x] 点击散点，选中站点并联动详情。
- [x] 点击 OD 行，定位到起点站。
- [x] 模拟空数据，MapView / Scatter / Flow 显示空状态，不抛异常。
- [x] 恢复数据后，页面回到正常状态。
- [x] 窗口缩放时地图 canvas 自动 resize。
