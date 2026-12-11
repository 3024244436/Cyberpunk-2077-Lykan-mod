# 01 · 从零到上车的路线图

> 目标：游戏里出现一辆叫 **W Motors Lykan Hypersport** 的车，能在车商买到、能开、轮子会转、门能开、撞了会掉件。
> 阅读顺序：本文件从头到尾 → 每进入一个阶段，翻到 `03-file-anatomy.md` 对应小节查字段。

## 先认清工作量分布

| 工作类型 | 占比 | 说明 |
|---|---|---|
| 3D 建模 / 改模 / UV / 材质 | **~60%** | 莱肯的车身、内饰、灯具、轮毂；没有模型就没有 mod |
| Blender 里摆位与拆分 | ~20% | 门、轮、玻璃要按游戏要求的位置与轴向导出，纯手工对位 |
| WolvenKit 资源编辑 | ~15% | `.ent / .app / .rig` 改路径、复制组件、填 transform |
| Tweak / 本地化 / 打包 | ~5% | 本仓库 `src/` 已给模板，改改数值即可 |

**结论：这不是"写代码"的项目，是"美术 + 资源工程"的项目。** 配置部分我可以帮你全部写完，模型和摆位只能你自己在 Blender 里做。

---

## 阶段 0 · 准备（0.5 天）

### 0.1 保护现有环境

你的游戏目录已经被大量 mod 占用，**任何一次实验前先做一次快照**：

```powershell
$g = 'G:\SteamLibrary\steamapps\common\Cyberpunk 2077'
Copy-Item "$g\r6\tweaks"  "G:\backup\r6-tweaks-$(Get-Date -f yyyyMMdd)"   -Recurse
Copy-Item "$g\archive\pc\mod" "G:\backup\archive-mod-$(Get-Date -f yyyyMMdd)" -Recurse
```

存档也备份一份：`C:\Users\<你>\Saved Games\CD Projekt Red\Cyberpunk 2077\`。

### 0.2 安装工具

见 `02-environment.md`。装完的验收标准：

- [ ] WolvenKit 能打开 `G:\SteamLibrary\steamapps\common\Cyberpunk 2077\archive\pc\content\basegame_4_gamedata.archive` 并浏览资源
- [ ] Blender 4.5 的插件列表里有 WolvenKit IO（能导入 `.glb`、导出 `.glb`）
- [ ] WolvenKit 里 `Tools → Options → Game Path` 指向游戏根目录

### 0.3 建项目

WolvenKit `File → New Project`：

- 项目名：`w_lykan_hypersport`（全小写、下划线，这个名字会成为你所有资源的路径前缀）
- 位置：`E:\W Motors Lykan Hypersport\mod\w_lykan_hypersport\`
- 生成的 `.cpmodproj` 不要手动改

**路径唯一化铁律**：打包后 archive 内的每个资源路径都必须以 `w_lykan_hypersport\` 开头。
在 WolvenKit 项目里对应的物理位置是 `source\archive\w_lykan_hypersport\...`（WolvenKit 10 起资源收在 `source\` 下，`archive\` 才是会被打包的目录）。
原因：多个车 mod 会同时改 `base\vehicles\sport\...`，路径撞车就互相覆盖。

---

## 阶段 1 · 先让一辆"原版车"以你的名字能开（1–2 天）

> 这一步**不碰模型**。目的是把 `.ent / .app / .tweak / .xl / 打包 / 进游戏` 这条链路跑通。
> 90% 的新手卡在这里而不是卡在建模。

### 1.1 选基座车

| 基座 | 优点 | 缺点 |
|---|---|---|
| `v_sport1_rayfield_caliburn`（推荐） | 中置两座超跑，车身尺寸/坐姿/相机参数最接近莱肯；有 CrystalCoat 支持 | 门是普通侧开，不是莱肯的反开门 |
| `v_sport1_quadra_turbo_r` | 后驱手感，改装参考多 | 四座轿跑，比例差得远 |
| `v_standard2_villefort_columbus` | 无 | 完全不适合 |

**选 Caliburn**。莱肯 780 匹后驱、中置，Caliburn 的车身比例和相机参数直接复用能省掉大量调参。

### 1.2 把基座资源加进项目

WolvenKit 的 Asset Browser 搜索并双击加入项目，然后**重命名 + 改路径**：

```
v_sport1_rayfield_caliburn__basic_01.ent   → w_lykan_hypersport\vehicles\w_lykan_body.ent
v_sport1_rayfield_caliburn__basic_01.app   → w_lykan_hypersport\vehicles\w_lykan_body.app
vehicle rig（路径在 .ent 的 components[vehicle_rig] 里）     → w_lykan_hypersport\vehicles\w_lykan_body.rig
deformation rig（路径在 .ent 的 components[deformation_rig]）→ w_lykan_hypersport\vehicles\w_lykan_deform.rig
```

> 两个 `.rig` 的文件名不要猜，**从 `.ent` 里读实际路径**再加进项目。
> 不同车的命名差别很大（`__basic_01.rig`、`__dlc_01.rig`、`_deform.rig` 都有可能）。

改完路径要**在 `.ent` 里把所有内嵌路径同步改掉**：

- `components` 里 `vehicle_rig` 的 `rig` → 你的 `w_lykan_body.rig`
- `deformation_rig` 的 `rig` → 你的 `w_lykan_deform.rig`
- 所有 `*.mesh` 引用的路径（下一步再换，先保证能加载）

> WolvenKit 重命名资源时勾选 "Update in Project Files" 会自动改引用；不勾就得手动改。

### 1.3 写车辆记录并注册

用 `src/tweaks/w_lykan_hypersport.tweak` 模板，改两个字段即可：

- `entityTemplatePath` → `"w_lykan_hypersport\vehicles\w_lykan_body.ent"`
- `appearanceName` → 你 `.ent` 里 appearance 的名字

然后打包：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 -Deploy
```

### 1.4 验收

进游戏，用 **VirtualCarDealer** 或 **CET 控制台**刷出这辆车（CET 控制台：`Game.GetVehicleSystem():SpawnVehicle("Vehicle.w_lykan_hypersport")`，具体签名以你 CET 版本为准）。

- [ ] 车能刷出来，外观是 Caliburn
- [ ] 能上车、能开、能撞
- [ ] `r6/logs` 与 `Cyberpunk 2077\red4ext\logs` 无红字

**过了这关，剩下的都是替换美术资源。**

---

## 阶段 2 · 把车身换成莱肯（1–2 周）

### 2.1 模型准备（Blender）

莱肯的模型来源见 `05-assets-licensing.md`。拿到模型后先做这些**规范检查**，全部通过再往下：

| 检查项 | 要求 | 不改会怎样 |
|---|---|---|
| 单位/比例 | 车长 ≈ 4.48 m、宽 1.94 m、高 1.17 m（真车尺寸） | 车在游戏里巨大或蚂蚁 |
| 朝向 | **以原版 Caliburn 的 body mesh 为参照**：把它导入 Blender 垫在下面，让莱肯车头朝同一方向、同一条中轴线 | 车倒着开或侧着开 |
| 原点 | 车辆几何中心在地面投影点，Z=0 贴地 | 车陷地或悬浮 |
| 三角面数 | 车身 ≤ 8 万三角面（含内饰），单 mesh 越精简越好 | 掉帧、显存炸 |
| 部件拆分 | body / door_fl / door_fr / hood / trunk / window_* / wheel_fl/bl + tire / caliper / interior / 灯具 | 后面动态件没法做 |
| UV | 车身至少一套 UV0，不重叠 | 贴图花掉 |

拆分命名直接照原版车的组件命名走（`.app` 里 `entPhysicalMeshComponent` 的 `name`）：
`body_01`、`door_fl_a`、`door_fr_a`、`hood_a`、`trunk_a`、`window_f`、`window_fl_a`、`wheel_fl`、`tire_01_fl_a` …

### 2.2 导出与导入

1. Blender：`File → Export → glTF 2.0`，先用**默认导出设置**（`+Y Up` 保持勾选，WolvenKit 导入时会做坐标转换），导出到项目 `raw\w_lykan_hypersport\...`
   > 如果进游戏后整台车躺倒或立起来，再回来切换 `+Y Up` 重导一次——不同模型的建模轴向不一样，这是常见的第一道坎。
2. WolvenKit：`Tools → Import → glTF`，选你的 `.glb`，生成 `.mesh`
3. 材质：Wkit 里 `Tools → Import → Textures` 把贴图转成 `.xbm`，然后建 `.mi`（材质实例）

### 2.3 在 `.app` 里换 mesh

打开 `w_lykan_body.app`：

- `appearances → <你的外观名> → components`：把每个 `entPhysicalMeshComponent` 的 `mesh` 路径换成你的 `.mesh`
- **同一外观的 `AppearanceVisualController → appearanceDependency` 列表里也要换**（只改一处会闪退或显示白模）

### 2.4 验收

- [ ] 车身是莱肯，比例正确，贴地
- [ ] 车内视角能看到正确的内饰/仪表台
- [ ] 没有部件缺失（对比 `03-file-anatomy.md` 的组件清单）

---

## 阶段 3 · 动态件摆位（最容易返工的一步）

这一步的规则和手工对位方法，官方指南写得比我细，**照着做**：
[Adding moving parts to your Vehicle](https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/vehicles/adding-moving-parts-to-your-vehicle)

核心规则浓缩成 4 条：

1. **动态件必须在"原点附近"导出**：车门的铰链点放在 Blender 原点 (0,0,0)，只平移不旋转。
   导出位置决定了动画怎么转它——不是它在游戏里停在哪。
2. **游戏里停在哪儿**，由 `deformation .rig` 里对应骨骼（如 `door_front_left_a`）的 `boneTransform` 的 XYZ 决定。
   值 = 原始位置的全局 XYZ − 导出位置的全局 XYZ。
3. **轮子/轮胎**：X 轴必须穿过轮胎圆心、不能有 Y/Z 轴旋转；左右两侧只做左侧，右侧靠镜像。
4. **轮胎和轮毂必须是两个 mesh**（不然爆胎逻辑失效）；刹车卡钳要单独 4 个 mesh。

### 3.1 需要改的骨骼清单

| 部件 | 骨骼（deformation rig） | 备注 |
|---|---|---|
| 前左门 / 前右门 | `door_front_left_a` / `door_front_right_a` | 莱肯是反开门，方向可能相反，需要试 |
| 后备箱 | `trunk_a` | |
| 引擎盖 | `hood_a` | 莱肯是中置，前面是行李厢 |
| 方向盘 | `steering_wheel_zro` | |
| 手部 | `steering_left` / `steering_right` | 手会穿模就微调这两个 |
| 四轮+悬挂 | `suspension_front_left/right`、`suspension_back_left/right` | deformation rig 和 vehicle rig **两个 rig 都要填** |

### 3.2 验收

- [ ] 开门动画里门绕铰链转，不穿车身
- [ ] 行驶时轮胎正确滚动、转向时前轮跟着转
- [ ] 过减速带时车身和轮子各自动，不分离
- [ ] 撞墙后车门/引擎盖能掉落

---

## 阶段 4 · 独立身份（2–3 天）

- [ ] `.ent` 里新建专属 appearance（名字带前缀，如 `w_lykan_hypersport__basic`）
- [ ] `.app` 里对应的 appearance 只保留你要的，删掉 Caliburn 的其他配色（减小体积、避免冲突）
- [ ] Tweak 记录改成独立值（见 `src/tweaks/w_lykan_hypersport.tweak`）：名称、马力、质量、齿比、驱动形式
- [ ] 本地化：`src/localization/*.json` + `w_lykan_hypersport.archive.xl`
- [ ] 图标：`UIIcon_Record` + `.inkatlas`（可以从原版 `car_manufacturer` 里抄一张图改）
- [ ] VirtualCarDealer 的 `dealerAtlasPath / dealerPartName / dealerPrice / dealerCred`

---

## 阶段 5 · 手感与音效（2–3 天）

| 项目 | 位置 | 调法 |
|---|---|---|
| 极速/加速 | `vehEngineData` 的 `gears` 与 `engineMaxTorque` | 莱肯：780 hp、960 Nm、7 速双离合、极速 395 km/h |
| 车重与重心 | `vehDriveModelData` 的 `total_mass` / `center_of_mass_offset` | 真车 1380 kg；中置引擎重心偏后 |
| 悬挂 | `vehDriveModelData.wheelSetup` | 先抄 Saleen S7 LM 的数值，再微调 |
| 驱动形式 | `wheelSetup` 用 `VehicleWheelDrivingSetup_4_RWD` | 莱肯是后驱 |
| 引擎声 | `player_audio_resource` | 先用 `v_car_quadra_type_66`（实测可用），再用 Asset Browser 搜 `v_car_` 找更像的 |
| 破坏 | `destruction` | 抄 Caliburn 的 `VehicleDestructionParamsCaliburn` |
| 车漆 | `customizableAppearance` + `hasVisualCustomization` + `CrystalCoat_2_12` tag | 见 [CrystalCoat 指南](https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/vehicles/crystalcoat-tm-1/project-setup) |

---

## 阶段 6 · 发布（1 天）

1. `powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 -Package` 生成 Nexus 用的 zip（含 `archive/` 和 `r6/`）
2. 干净存档测试：新开档、只装你的车 mod + 前置框架
3. Nexus 页面必须写：**需要的前置**（ArchiveXL / TweakXL / VirtualCarDealer / Codeware）、**冲突说明**、**卸载方法**
4. 版权声明（见 `05-assets-licensing.md`）

---

## 时间预期（每天 2 小时）

| 阶段 | 新手 | 有 3D 基础 |
|---|---|---|
| 0 准备 | 0.5 天 | 0.5 天 |
| 1 链路跑通 | 2–3 天 | 1 天 |
| 2 车身替换 | 10–15 天 | 5–7 天 |
| 3 动态件 | 7–10 天 | 3–5 天 |
| 4 独立身份 | 2–3 天 | 1–2 天 |
| 5 手感音效 | 3–5 天 | 2 天 |
| 6 发布 | 1–2 天 | 1 天 |
| **合计** | **约 1.5–2 个月** | **约 3 周** |

如果你只是想要一辆莱肯开着玩、不打算发布——**先看 Nexus 有没有人做过**，再做路线 A（换壳）就够，1–2 周能上车。
