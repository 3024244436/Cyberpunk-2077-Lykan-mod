# W Motors Lykan Hypersport (Neon Edition) — Cyberpunk 2077 车辆 Mod

将 **1:1 W Motors Lykan Hypersport（Neon Edition 黑蓝霓虹版）** 作为独立可购买、可驾驶车辆引入《赛博朋克 2077》，基于 `Vehicle_4w_Default` 独立记录构建，**不修改、不覆盖任何原版车辆（含石中剑）**。

## 特性一览（ai给我写的）

- **1:1 真车比例车身**：亮黑金属漆 + 电光蓝自发光饰条 + 暗碳纤维引擎盖/尾翼 + 红色回旋镖尾灯
- **完整动态部件**：
  - 独立可开合左右车门（无碰撞弹飞）
  - 精确对齐 `2.62m` 轴距的四轮与打孔金属刹车盘 + 独立静止红色刹车卡钳 + 赛博朋克原版跑车胎纹
  - 可随转向转动的中置方向盘 + 完整原版贴图座舱
  - 贴合 1:1 车身尺寸的独立物理碰撞体（`w_lykan_collider.phys`）
- **完全独立命名空间**：所有 `.ent / .app / .rig / .phys / .mesh / .xbm` 均位于 `w_lykan_hypersport\` 目录下，零原版文件冲突

---

## 前置依赖

游戏目录需已安装以下基础框架（建议使用最新版本）：

- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- [ArchiveXL](https://www.nexusmods.com/cyberpunk2077/mods/4198)
- [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197)
- [Cyber Engine Tweaks (CET)](https://www.nexusmods.com/cyberpunk2077/mods/107)（用于控制台刷车测试）
- （可选）[Virtual Car Dealer](https://www.nexusmods.com/cyberpunk2077/mods/4454)（用于车商界面购买）
- 剩下就是CET控制台相关的mod（打赛博朋克mod的肯定都装了）

---

## 部署方法

### 方式一：一键脚本部署（推荐）

在仓库根目录打开 PowerShell，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Deploy -GamePath "你的赛博朋克2077根目录"
```

> ```powershell
> powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Deploy
> ```

脚本会自动把以下文件复制到游戏目录：
- `mod\w_lykan_hypersport\packed\archive\pc\mod\w_lykan_hypersport.archive` → `<游戏根目录>\archive\pc\mod\`
- `mod\w_lykan_hypersport\packed\archive\pc\mod\w_lykan_hypersport.archive.xl` → `<游戏根目录>\archive\pc\mod\`
- `src\tweaks\w_lykan_hypersport.tweak` → `<游戏根目录>\r6\tweaks\w_lykan_hypersport\`

### 方式二：手动复制部署

直接将仓库里的文件按如下路径复制到游戏根目录：

```text
<Cyberpunk 2077 根目录>/
├── archive/pc/mod/
│   ├── w_lykan_hypersport.archive
│   └── w_lykan_hypersport.archive.xl
└── r6/tweaks/w_lykan_hypersport/
    └── w_lykan_hypersport.tweak
```

### 方式三：生成发布压缩包（适配 Vortex / 手动分发）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Package
```

会在 `dist\w_lykan_hypersport.zip` 生成标准目录结构的安装包，可直接拖入 Vortex 安装。

---

## 游戏内获取车辆

部署完成后**重启游戏**，可通过以下两种方式获得车辆：

1. **CET 控制台解锁到车库（推荐）**：
   按 `~` 打开 CET 控制台，输入：
   ```lua
   Game.GetVehicleSystem():EnablePlayerVehicle("Vehicle.w_lykan_hypersport", true, false)
   ```
   然后按 **V 键** 即可在车库列表召唤。
2. **Virtual Car Dealer 车商购买**：在电脑网页端车商界面直接购买（需要安装虚拟汽车经销商，N网直接搜即可。

---

## 开发者二次修改与打包流程

如果你在 WolvenKit 或 Blender 中修改了模型、材质或骨架：

1. **关闭 WolvenKit 中所有已打开的 `.mesh / .ent / .app` 标签页（不要保存旧缓存）**；
2. 在 WolvenKit 中点击 **`Pack Project`**，生成最新 `mod\w_lykan_hypersport\packed\archive\pc\mod\w_lykan_hypersport.archive`；
3. 运行一键部署命令：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Deploy
   ```
4. 重启游戏验证效果（建议在 Steam 启动项添加 `-skipStartScreen` 跳过片头动画）。

---

## 目录结构

```text
README.md                            项目说明与部署文档
src/
  tweaks/w_lykan_hypersport.tweak    TweakXL 车辆记录（物理、轮胎、引擎、车商参数）
  w_lykan_hypersport.archive.xl      ArchiveXL 本地化清单
  localization/                      中英文车辆名称与简介
mod/
  w_lykan_hypersport/
    w_lykan_hypersport.cpmodproj     WolvenKit 工程文件
    source/archive/                  Mod 源文件（.ent/.app/.rig/.phys/.mesh/.xbm）
    packed/                          WolvenKit 打包产物（可直接部署）
tools/
  build.ps1                          一键部署 / 打包发布 zip 脚本
  check-env.ps1                      环境自检脚本
docs/                                开发路线图、文件结构与排错文档
```
## 实机演示视频
 https://v.douyin.com/VMQ60cLBWOk/
