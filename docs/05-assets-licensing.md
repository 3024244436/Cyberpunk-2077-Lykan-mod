# 05 · 模型来源、真实参数与版权

## 1. 莱肯 Hypersport 真车参数（写进 tweak 用）

| 项目 | 数值 | 备注 |
|---|---|---|
| 年份 | 2013（量产 2014） | `vehicleUIData.productionYear` |
| 引擎 | 3.7 L 双涡轮水平对置六缸（Ruf 调校） | 中置 |
| 最大功率 | 780 hp / 582 kW @ 7100 rpm | `horsepower` 用 780 |
| 最大扭矩 | 960 Nm @ 4000 rpm | `engineMaxTorque` |
| 变速箱 | 7 速 PDK 双离合 | 7 个 gear |
| 驱动 | 后驱 | `VehicleWheelDrivingSetup_4_RWD` |
| 0–100 km/h | 2.8 s | 用齿比 + `engineMaxTorque` 逼近 |
| 极速 | 官方 395 km/h（实测争议 385） | 游戏内不需要真的 395，手感 > 数字 |
| 车重 | 1380 kg | `total_mass` / `chassis_mass` |
| 尺寸 | 4480 × 1940 × 1170 mm | Blender 建模基准 |
| 轴距 | 2625 mm | 轮距定位基准 |
| 产量 | 7 台 | 设定里可以做成"唯一一台" |

游戏内定位建议：**Hypercar / 顶级**，售价 30–60 万欧元，`dealerCred` 45–60。

---

## 2. 模型从哪来（按推荐度排序）

| 来源 | 优点 | 风险 | 适合 |
|---|---|---|---|
| **自己建 / 用现成 base 改** | 完全可控，可商用 | 耗时最长 | 想发布、想长期做 |
| **购买商用授权模型**（TurboSquid / CGTrader / Hum3D / 3DModels.org） | 拓扑、UV、内饰齐全，最省时间 | 要花钱（$80–$400）；**必须看清授权是否允许用于游戏 mod 再分发** | 推荐：一次性投入换 2 周时间 |
| **Sketchfab / 免费站** | 免费 | 授权五花八门：CC-BY 要署名、CC-BY-NC 禁商用、很多是盗版转卖；**拓扑常常是三角面糊** | 只适合先跑通流程（白模） |
| **AI 图生 3D / 3D 生成** | 快 | 拓扑全乱、UV 不可用、无法做动态件拆分 | 不推荐 |
| **从别的游戏 rip**（Forza / GTA / The Crew） | 免费且好看 | **侵权，Nexus 会下架，可能封号** | 不要 |

### 拿到模型后必须先做的检查

见 `01-roadmap.md` 阶段 2.1 的表格。补充三条：

1. **内饰是不是独立 mesh**：没有内饰 → 第一人称没法看
2. **是否已有轮胎/轮毂分离**：没有 → 自己切，轮毂必须和轮胎分开
3. **是否带 PBR 贴图**（baseColor / normal / roughness / metalness / AO）：只有 baked 贴图 → 你需要重新做材质

---

## 3. 版权：说清楚，别踩雷

三层权利要分开看：

| 权利 | 谁持有 | 你需要注意什么 |
|---|---|---|
| **车辆外观设计**（工业设计） | W Motors | 用于非商业 fan art 通常没人管；但**商用（卖钱、付费墙）风险很高** |
| **商标**（W Motors 名字、Lykan 名字、logo） | W Motors | 游戏内展示名字属于合理使用范畴，但**不要用官方 logo 做 mod 图标/宣传图** |
| **你用的 3D 模型** | 模型作者 | 商用模型授权通常**禁止再分发原始模型文件**；你打包进 `.archive` 就是再分发 |

### 实操建议

1. **mod 免费发布，不开付费墙**（Nexus 的 DP 捐赠点可以）
2. 模型作者的授权允许"用于游戏 mod 并署名"才用；不允许就换模型
3. Nexus 页面写明：
   ```
   3D model: <作者/来源> — licensed for non-commercial use, do not reupload the model separately.
   Vehicle design and trademarks belong to W Motors. This is a non-commercial fan work.
   ```
4. 游戏内品牌名可以用虚构化处理降低风险，例如：
   - `W-M Lykan` / `Lykan Hypersport`（保留车名，不用官方 logo）
   - 或做成赛博朋克风格的虚构厂商：`Rayfield Lykan`（RAyfield 是游戏里既有的虚构品牌，玩家接受度高）
5. **不要打包原版游戏的资源文件**（从 Caliburn 提取的 mesh 不能单独分发；只能以"覆盖 + 你的新资源"形式存在，且路径要唯一化）

> 现实参考：Nexus 上大量真实车辆 mod（Porsche GT3 RS、Bugatti Chiron、Koenigsegg Jesko）长期存在，
> 说明 CDPR 与厂商对非商业 mod 相对宽容。但**被投诉下架是随时可能发生的**，所以：免费、署名、不商用。
