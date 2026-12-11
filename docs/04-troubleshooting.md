# 04 · 踩坑与排错

## 先学会看日志

出问题第一件事不是改文件，是找日志：

| 日志 | 位置 | 看什么 |
|---|---|---|
| TweakXL | `G:\...\Cyberpunk 2077\red4ext\logs\TweakXL.log` | `failed to load` / `record not found` / 语法错误行号 |
| ArchiveXL | `G:\...\red4ext\logs\ArchiveXL.log` | `.xl` 解析失败、资源路径不存在 |
| redscript | `G:\...\r6\logs\scc.log` | `.reds` 编译错误（纯车 mod 一般无关） |
| CET | `G:\...\bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log` | 刷车命令报错 |
| 崩溃 | `%LOCALAPPDATA%\CD Projekt Red\Cyberpunk 2077\CrashInfo.json` | 最后加载的资源 |

**原则：一次只改一个变量，改完立刻进游戏验证。** 车 mod 的 bug 不会自我暴露，只会表现为"车不对"。

---

## 症状 → 原因 → 修法

### 1. 车刷不出来，或者刷出来是原版 Caliburn

| 可能原因 | 怎么确认 | 修 |
|---|---|---|
| tweak 没被加载 | TweakXL.log 里搜你的 record 名，没有就是没加载 | 文件必须在 `r6\tweaks\<你的文件夹>\`，扩展名 `.tweak` 或 `.yaml` |
| `package` 声明错 | 文件头 `package Vehicle` 缺失 | 照 `src/tweaks/w_lykan_hypersport.tweak` 抄 |
| 语法错 | 日志有 `unexpected token` / 行号 | 少逗号、少分号、字符串没引号 |
| `entityTemplatePath` 指向不存在 | ArchiveXL.log 有 `resource not found` | 路径用**反斜杠**、相对 archive 根、不带盘符 |
| 记录名重复 | 两个 mod 用同名 record | 换成 `Vehicle.w_lykan_hypersport` 这种带前缀的名字 |

刷车测试用 CET，比跑车商快：
```lua
Game.GetVehicleSystem():SpawnVehicle("Vehicle.w_lykan_hypersport")
```
（签名随 CET 版本可能不同，报错就查 CET 的 `Game` 文档）

---

### 2. 车是白模 / 紫黑格 / 全黑

| 原因 | 修 |
|---|---|
| `.app` 里 mesh 路径改了，`AppearanceVisualController` 里没改 | 两处必须同步 |
| 材质没打进包 / `resolvedDependencies` 缺 `.mi` | 把材质加进外观依赖列表 |
| `.mi` 里贴图路径指向原始 png 而不是 `.xbm` | 贴图必须先 `Tools → Import → Textures` 转 `.xbm` |
| 面法线反了 | Blender 里 `Shift+N` 重算法线，重新导出 |

---

### 3. 游戏启动就崩 / 进游戏读档崩

按概率排序：

1. **`.ent` 里有路径没改全**（还指向原版 Caliburn 的 rig/app，但文件已改名）→ 全局搜索 `caliburn` 逐个替换
2. **循环引用**：`.app` 指向 `.ent`，`.ent` 又指回 `.app` 的旧路径
3. **appearance 名不匹配**：tweak 的 `appearanceName` ≠ `.ent` 的 `appearances[].name`
4. **改了原版文件**：你把 `base\vehicles\sport\v_sport1_rayfield_caliburn__basic_01.ent` 本身改了 → 恢复原版，改成新路径

排查法：把 mod 拆成两半——只留 tweak（不改 ent），能进游戏说明 tweak 没问题；再加 ent，依此类推。

---

### 4. 轮子不转 / 轮子是歪的 / 轮子位置不对

| 症状 | 原因 | 修 |
|---|---|---|
| 完全不转 | 部件挂在 `body` 而不是 `wheel_*` 骨骼 | 改 `.app` 的 `parentTransform` |
| 转起来像陀螺 | 导出时轮子有 Y/Z 轴旋转 | 回 Blender 清旋转（`Alt+R` 后用 `N` 面板确认） |
| 转起来偏心 | X 轴没穿过轮心 | 对齐到原点，`Mesh → Snap → Selection to Cursor` |
| 位置对但一开就飞 | `boneTransform` 只改了 deformation rig | **两个 rig 都要填** |
| 左右不对称 | 右侧是镜像，X 值要取反 | `suspension_front_right.X = -suspension_front_left.X` |
| 卡钳不显示 | `.ent` 的 `vehicle_slots` 里缺 `brake_` 槽 | 从 Porsche 911 的 `.ent` 复制 4 个 `brake_` 槽过来 |

---

### 5. 开门时门飞走 / 门错位 / 门穿车身

- 门**静止时**位置错 → `boneTransform` 算错，重算（原始位置 − 导出位置）
- 门**开门过程中**飞出去 → 导出位置错了：铰链点没在原点
- 门穿进车身 → 铰链点位置和真车不同，微调导出位置，重测（要反复试 3–10 次）

官方指南（含截图）：[Adding moving parts to your Vehicle](https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/vehicles/adding-moving-parts-to-your-vehicle)

---

### 6. 名字显示 `LocKey#w_lykan_name`

按顺序查：

1. `.xl` 文件是否在 `archive\pc\mod\` 且文件名是 `xxx.archive.xl`
2. `.xl` 里的路径和 archive 内实际路径**完全一致**（反斜杠、大小写）
3. json 结构是否正确（最外层有没有多余逗号）
4. 游戏语言：你是中文，必须有 `zh-cn`；只写 `en-us` 时中文界面会退化成 key
5. TweakXL/ArchiveXL 日志是否报 `onscreens` 加载失败

---

### 7. 原版 Caliburn 变了样 / 别的车 mod 失效

**这是路径没唯一化的典型症状。** 检查：

- [ ] 你的所有资源路径都以 `w_lykan_hypersport\` 开头
- [ ] 没有修改 `base\` 开头的任何文件
- [ ] deformation rig 里的 `fuel_cap` / `fuel_snap` 骨骼改成了唯一名字
      （官方指南明确要求：不改会和被你镜像的原版车抢骨骼）

---

### 8. 车内视角穿模 / 看不到内饰

- 相机参数在 tweak 的 `vehDriver_FPPCameraParams`（`lookat_offset_vertical`）
- 座椅/方向盘骨骼位置不对 → deformation rig
- 内饰根本没做 → 阶段 2 漏了

---

### 9. 删了 mod 存档坏掉

- 车辆记录里 `savable = true` 时，存档会记录"玩家拥有这辆车"。删 mod 后读档会报缺失记录。
- **发布版**建议 `savable = true`（正常玩），但要在 Nexus 页面写清楚"删 mod 前先把车卖掉/丢弃"。
- **开发期**建议 `savable = false`，随便折腾不脏存档。

---

### 10. 掉帧 / 显存爆

| 指标 | 建议上限 |
|---|---|
| 车身三角面 | 8 万 |
| 单张贴图 | 4K（车身主贴图），其余 2K/1K |
| 材质数量 | ≤ 30 |
| 车内单独 LOD | 有内饰就要做 LOD1 |

WolvenKit 打包前会显示 archive 体积；**一个车 mod 超过 300 MB 就不正常**（参考：你装的 Koenigsegg 整包 12 MB）。

---

### 11. Vortex 装完没生效

- Vortex 用 `archive\pc\mod` 的**文件级部署**，你自己往那扔文件会被 Vortex 覆盖
- 开发期建议：**关掉 Vortex 部署**，手动 `-Deploy`；或者把文件名控制在你的前缀下
- 每次 Vortex 重新部署后检查 `xxx.archive.xl` 是否还在

---

### 12. 改了 tweak，游戏里完全没变化

**最常见的原因：只改了 src\tweaks\ 里的源文件，没同步到游戏。**

游戏读的是 G:\...\Cyberpunk 2077\r6\tweaks\<mod名>\*.tweak 里的副本，
src\ 只是仓库里的源文件，两者不自动同步。

正确循环（缺一步都看不到效果）：

```
改 src\tweaks\*.tweak
  -> powershell -File tools\build.ps1 -Deploy
  -> 完全退出游戏进程，重新启动
  -> 验证
```

**回主菜单、读档都不算重启**：TweakXL 只在进程启动时把 tweak 读进内存，
运行中改文件不会重载。

自查两边的修改时间和内容：

```powershell
# 源文件
Select-String "src\tweaks\*.tweak" -Pattern "dealerPrice"
# 游戏内副本
Select-String "G:\...\r6\tweaks\w_lykan_hypersport\*.tweak" -Pattern "dealerPrice"
```

两份的时间戳/内容不一致，就是没部署。