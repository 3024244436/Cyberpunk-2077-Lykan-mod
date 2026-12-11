# 参考样本索引（你本机现成的教材）

> 这些文件已经在你机器上，是**最贴近实战**的参考。学习结构随便看；
> 发布时不能复制它们的 mesh / 材质 / .ent（那是别人的作品），
> 你自己的基底要从**原版 Caliburn** 提取。

## 1. 车辆 Tweak 记录（最有价值）

| 文件 | 为什么值得看 |
|---|---|
| `G:\SteamLibrary\steamapps\common\Cyberpunk 2077\r6\tweaks\saleen_s7_lm\saleen_s7_lm.tweak` | **770 行最完整样本**：车辆记录 + drive model + 7 段齿比 + 破坏参数（玻璃、掉落件、变形区）+ 车商字段。做莱肯时直接对照 |
| `...\r6\tweaks\koenigsegg_jesko\koenigsegg_jesko.yaml` | **YAML 增量写法**：`$base` 继承原版 + `!append` / `!remove` 改数组，代码量最小 |
| `...\r6\tweaks\porsche_gt3_rs\porsche_gt3_rs.yaml` | 另一个超跑参数样本 |
| `...\r6\tweaks\pagani_imola\pagani_imola.yaml` | 同上 |
| `...\r6\tweaks\lotus_evija\lotus_evija.yaml` | 电动超跑，注意它没有 gears |
| `...\r6\tweaks\ctrlsec\ctrlsec_UnboundR35_Nomad.yaml` | 改装车 + 自定义厂牌写法 |

## 2. 脚本 / 本地化

| 路径 | 内容 |
|---|---|
| `...\r6\scripts\lotus_evija\lotus_evija.reds` | 车 mod 附带的 redscript 示例 |
| `...\archive\pc\mod\koenigsegg_jesko.xl` | 只有 localization 的最小 `.xl` |
| `...\archive\pc\mod\VirtualCarDealer.archive.xl` | 多语言 onscreens 的 `.xl` 完整例子 |

## 3. Archive（用 WolvenKit 打开看内部结构）

| 文件 | 内部资源路径前缀 |
|---|---|
| `...\archive\pc\mod\koenigsegg_jesko.archive` | `base\vehicles\sport\`、`base\localization\` |
| `...\archive\pc\mod\saleen_s7_lm.archive` | `cast\vehicles\sport\`、`cast\gameplay\` |
| `...\archive\pc\mod\_lotus_evija.archive` | `base\vehicles\sport\lotus_evija\` |
| `...\archive\pc\mod\void_Ferrari_Enzo.archive` | `base\yv\axl\`（第三方作者的独立命名空间） |

> 看别人的 archive 时重点看：**哪几个资源文件、路径怎么组织、`.xl` 怎么配**。
> 不要看模型面数/材质——那是他们的资产。

## 4. 原版车辆资源（你的合法基底）

用 WolvenKit Asset Browser 搜索这些，加进项目：

| 搜索词 | 得到 |
|---|---|
| `v_sport1_rayfield_caliburn` | `.ent` / `.app` / `.rig` / 车身 `.mesh` — **推荐基底** |
| `v_sport1_quadra_turbo_r` | 后驱参考、引擎数据参考 |
| `v_sport2_porsche_911turbo` | **官方车辆绑定指南用的样本**，门/轮 rig 结构最标准 |
| `vehicle_template.ent` | `base\vehicles\common\gameplay\vehicle_template.ent`，通用模板 |
| `Vehicle.v_sport1_rayfield_caliburn`（Tweak Browser） | 完整车辆记录，含全部默认字段值 |

## 5. 日志与存档

| 内容 | 路径 |
|---|---|
| 游戏 | `G:\SteamLibrary\steamapps\common\Cyberpunk 2077` |
| 存档 | `C:\Users\73436\Saved Games\CD Projekt Red\Cyberpunk 2077\` |
| 用户设置/崩溃 | `C:\Users\73436\AppData\Local\CD Projekt Red\Cyberpunk 2077\` |
| 框架日志 | `G:\...\Cyberpunk 2077\red4ext\logs\` |
| 脚本日志 | `G:\...\Cyberpunk 2077\r6\logs\` |
| CET 日志 | `G:\...\Cyberpunk 2077\bin\x64\plugins\cyber_engine_tweaks\` |
| Vortex 部署记录 | `G:\...\Cyberpunk 2077\vortex.deployment.json` |

## 6. 已装框架版本（改 tweak 出问题时先对照）

```
ArchiveXL 1.28.8   TweakXL 1.12.2   Codeware 1.21.4   redscript 0.5.31   CET 1.38
游戏 2.5（exe 3.0.5813403）
```
