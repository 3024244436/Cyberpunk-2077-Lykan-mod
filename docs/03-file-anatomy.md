# 03 · 文件解剖：每个文件管什么

一辆车 mod 由 5 类文件组成。理解这张图，90% 的"该改哪儿"问题就没了：

```
tweak 记录（Vehicle.w_lykan_hypersport）
   │  entityTemplatePath
   ▼
.ent  ── 实体：把组件挂到一辆"车"上
   ├─ components[deformation_rig] → deform.rig   （骨骼：门/方向盘/悬挂的世界位置）
   ├─ components[vehicle_rig]     → body.rig     （车轮/悬挂的物理位置）
   ├─ components[vehicle_slots]   → 轮胎/卡钳挂点、座位、车灯插槽
   └─ appearances[]               → 每个外观指向一个 .app 外观名
        │
        ▼
     .app ── 外观：这辆车"长什么样"
        ├─ appearances[].components[] → entPhysicalMeshComponent（哪个 mesh、挂在哪个骨骼）
        ├─ AppearanceVisualController → 运行时换装依赖（改 mesh 必须同步改这里！）
        └─ resolvedDependencies       → 材质/贴图依赖
             │
             ▼
          .mesh + .mi + .xbm      （几何 + 材质实例 + 贴图）
```

---

## 1. `.tweak` — 车辆记录（游戏怎么"理解"这辆车）

TweakXL 加载 `r6/tweaks/<mod名>/*.tweak` 或 `*.yaml`。模板见 `src/tweaks/w_lykan_hypersport.tweak`。

### 必须改的字段

| 字段 | 作用 | 改错会怎样 |
|---|---|---|
| `entityTemplatePath` | 指向你的 `.ent` | 车刷不出来 / 刷出来是原版车 |
| `appearanceName` | 必须等于 `.ent` 里 `appearances[].name` | 白模或透明 |
| `displayName` | `"LocKey#w_lykan_name"`，配合本地化 | 显示 `LocKey#...` 原文 |
| `manufacturer` | 厂商记录 `Vehicle.<厂商名>` | 车商界面厂商错乱 |
| `vehicleUIData` | 年份/马力/质量/驱动/简介 | 界面数字不对 |
| `icon` | `UIIcon.<名字>` | 图标空白 |
| `vehEngineData` / `vehDriveModelData` | 手感 | 车开起来像船或像火箭 |
| `player_audio_resource` | 引擎声 CName | **静音**或报缺失 |

### 两个"注册"点

```
vehicle_list { list += ["Vehicle.w_lykan_hypersport"]; }   // 进全局车表（车商/生成用）
```
YAML 写法：
```yaml
Vehicle.vehicle_list.list:
  - !append t"Vehicle.w_lykan_hypersport"
```

VirtualCarDealer 额外认 4 个自定义字段（不是游戏原生）：
`dealerAtlasPath`（.inkatlas）、`dealerPartName`、`dealerPrice`、`dealerCred`。

---

## 2. `.ent` — 实体

打开后你会看到这几块：

| 区块 | 内容 | 什么时候动 |
|---|---|---|
| `appearances` | 外观名 + 指向的 `.app` 外观 | 新增/改名外观 |
| `components` → `vehicle_rig` | `rig` 路径（车轮、悬挂的物理骨架） | 换基座车时 |
| `components` → `deformation_rig` | `rig` 路径（门、方向盘、手部骨骼） | 换基座车时 |
| `components` → `vehicle_slots` | 骨骼列表：`wheel_front_left`、`brake_*`、座位、车灯 | 加刹车卡钳时必须补 `brake_` 槽 |
| `components` → `EffectSpawner*` | 特效（尾气、CrystalCoat 变色闪光） | 开 CrystalCoat 时 |

**关键概念**：`.ent` 里的骨骼**只是名字**，真正的位置在 `.rig` 文件里。

---

## 3. `.app` — 外观

这是你换车身时改得最多的文件。

### 3.1 `appearances[].components[]`

每个 `entPhysicalMeshComponent` 大致长这样：

| 字段 | 例子 | 说明 |
|---|---|---|
| `name` | `body_01` | 组件名，与 destruction 参数里的名字对应 |
| `mesh` | `...\w_lykan_body_01.mesh` | 你的模型 |
| `parentTransform` | `body` / `door_front_left_a` | **挂在哪个骨骼上** |
| `localTransform` | 位置/旋转/缩放 | 摆位微调用（卡钳对位主要改这里） |
| `chunkMask` / `renderResourceBlob` | — | 一般别动 |

### 3.2 `AppearanceVisualController`

这是**运行时外观切换**的依赖表。你把 `body_01` 的 mesh 换成自己的，必须在这里同样换一遍，
否则会出现：白模、材质丢失、或换外观时闪退。

### 3.3 `resolvedDependencies`

外观依赖的材质/贴图/贴花列表。**新增材质时要把 `.mi` 加进来**，否则打包后材质引用丢失（编辑器里正常、游戏里紫黑格）。

---

## 4. `.rig` — 两种骨架，别混

| 文件 | 在 `.ent` 的位置 | 管什么 | 你要改的骨骼 |
|---|---|---|---|
| body rig | `components[vehicle_rig].rig` | 车轮、悬挂的运动学 | `suspension_front_left/right`、`suspension_back_left/right` 的 XYZ |
| deformation rig | `components[deformation_rig].rig` | 门、引擎盖、后备箱、方向盘、手 | `door_front_left_a`、`door_front_right_a`、`hood_a`、`trunk_a`、`steering_wheel_zro`、`steering_left/right` |

**同一个部件的位移值要同时写进两个 rig**（车轮/悬挂尤其如此），只写一个的症状是：
Entity Preview 里位置对了，进游戏轮子却和车身分离。

### `boneTransform` 怎么算

```
boneTransform.X = 原始位置.X − 导出位置.X
boneTransform.Y = 原始位置.Y − 导出位置.Y
boneTransform.Z = 原始位置.Z − 导出位置.Z
```
位置取 Blender 里**全局坐标**（`N` 面板 → 点 GLOBAL），选中整个部件（含所有子网格）再读。

> 官方原文：这个值只影响**动画怎么带动网格**，不影响静止时它在哪。静止位置由导出位置决定。
> 所以"导出位置"选错 → 开门时门会飞出去；"boneTransform"算错 → 门静止时就错位。

---

## 5. `.archive.xl` — ArchiveXL 清单

最小可用内容（本仓库 `src/w_lykan_hypersport.archive.xl`）：

```yaml
localization:
  onscreens:
    en-us:
      - w_lykan_hypersport\localization\en-us.json
    zh-cn:
      - w_lykan_hypersport\localization\zh-cn.json
```

它的作用：告诉 ArchiveXL "这个 archive 里有本地化文件，路径在这里"。
如果没有它，`LocKey#w_lykan_name` 永远显示原文。

---

## 6. 组件命名规范（照抄，别自创）

`destruction` 参数、`vehicle_slots`、门开合逻辑都按**名字**找组件。自定义名字会导致撞车不掉件、门打不开。

| 部件 | 标准名字 |
|---|---|
| 车身 | `body_01` |
| 前左门 / 前右门 | `door_fl_a` / `door_fr_a` |
| 后备箱 | `trunk_a` |
| 引擎盖 | `hood_a` |
| 前挡 / 后挡 | `window_f` / `window_b` |
| 前左窗 / 前右窗 | `window_fl_a` / `window_fr_a` |
| 车灯 | `head_light_01`、`brake_light_01`、`position_light_left_01`、`reverse_light_left_01` |
| 轮胎 | `tire_01_fl_a`（爆胎态 `tire_flat_01_fl_a`） |
| 轮毂 | `wheel_fl`（挂在 `wheel_front_left` 骨骼） |
| 刹车卡钳 | 任意，但要在 `vehicle_slots` 里挂到 `brake_*` 骨骼 |
| 后视镜 | `v_..._door_fl_mirror_01` |

---

## 7. 从哪里抄（你机器上的现成教材）

详细路径见 `reference/sample-index.md`。三个最有价值的样本：

| 样本 | 教学价值 |
|---|---|
| `r6\tweaks\saleen_s7_lm\saleen_s7_lm.tweak` | **最完整的车辆记录**：770 行，包含 drive model、engine gears、破坏参数、门掉落规则、车商字段，注释齐全 |
| `r6\tweaks\koenigsegg_jesko\koenigsegg_jesko.yaml` | **YAML 写法**：用 `$base` 继承原版车 + `!append/!remove` 改数组，最省事的扩展方式 |
| `archive\pc\mod\koenigsegg_jesko.archive` 等 | 用 WolvenKit 打开可看到真实的 `.ent/.app` 结构（Assets → 搜索 `koenigsegg`） |

> 这些是别人的作品：**学习结构可以，发布时不能复制它们的 mesh/材质/ent**。
> 你自己从原版 Caliburn 提取的 `.ent/.app` 才是可以合法改动的基底。
