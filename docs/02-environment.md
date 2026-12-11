# 02 · 环境与工具

## 1. 你还缺什么

| 工具 | 用途 | 状态 |
|---|---|---|
| **WolvenKit** | 打开/编辑 `.ent .app .rig .mesh .mi`，导入 glb，打包 `.archive` | ❌ 未安装 |
| **WolvenKit Blender IO Suite**（Blender 插件） | Blender ↔ 游戏资源互导（`.glb`、`.rig`、`.anims`） | ❌ 未安装 |
| Blender 4.x | 建模、拆分、摆位 | ✅ `E:\blender-4.5.16-...` |
| .NET Desktop Runtime | WolvenKit 运行依赖 | ✅ 9.0.22 |
| 游戏本体 2.5 | 测试 | ✅ `G:\SteamLibrary\steamapps\common\Cyberpunk 2077` |
| 框架插件 | 加载 tweak / xl / 脚本 | ✅ ArchiveXL 1.28.8、TweakXL 1.12.2、Codeware 1.21.4、redscript 0.5.31 |
| 刷车工具 | 测试时把车叫出来 | ✅ VirtualCarDealer + CET 1.38 |

## 2. WolvenKit 安装

1. 下载：<https://github.com/WolvenKit/WolvenKit/releases>（选最新 release 的 `WolvenKit-win-x64.zip`；Nightly 有更新特性但更易崩，**第一次做车 mod 用稳定版**）
2. 解压到 **不含中文和空格的路径**，建议 `E:\WolvenKit\`
3. 双击 `WolvenKit.exe`。首次启动会要求设置游戏路径，**WolvenKit 9.x 要填的是游戏 exe，不是文件夹**：
   `Settings → Game Path` →
   `G:\SteamLibrary\steamapps\common\Cyberpunk 2077\bin\x64\Cyberpunk2077.exe`
   > 如果填成 `...\Cyberpunk 2077`（文件夹）会红框报
   > `Locate game executable (.exe) for full WolvenKit functionality.`
   > WolvenKit 会自己从 exe 反推出游戏根目录，不需要你再填一次。
4. 验收：左侧 Asset Browser 能搜到 `v_sport1_rayfield_caliburn`，双击能在预览里看到模型

### 版本匹配

WolvenKit 必须认识你游戏的资源版本。**游戏 2.5 需要较新的 WolvenKit**；如果打开资源报 `unsupported version` / 一堆红色 hash 错误，说明 WolvenKit 太旧，换最新 release 或 nightly。

同理，改完 tweak 后游戏报错时先确认：

| 插件 | 你当前版本 | 说明 |
|---|---|---|
| ArchiveXL | 1.28.8 | 加载 `.archive.xl`、本地化 |
| TweakXL | 1.12.2 | 加载 `.tweak` / `.yaml` 车辆记录 |
| Codeware | 1.21.4 | 部分脚本 mod 依赖 |
| redscript | 0.5.31 | `.reds` 编译 |

游戏更新后这四个必须一起更新，否则车 mod 会静默失效（车刷不出来、名字显示 `LocKey#...`）。

## 3. Blender 插件安装

1. 从 wiki 拿插件与安装说明：<https://wiki.redmodding.org/cyberpunk-2077-modding/for-mod-creators-theory/modding-tools/wolvenkit-blender-io-suite>
2. Blender → `Edit → Preferences → Add-ons → Install from Disk`，选下载的 `.zip`
3. 勾选启用，侧边栏出现 WolvenKit 面板

验收：`File → Import` 菜单里有 `glTF 2.0`（Blender 自带）且 `WolvenKit` 面板能导入 `.mesh`/`.glb`。

> 注意：**只有 `.glb` 是两边通用的交换格式**。`.mesh` 不能直接给 Blender，Blender 文件 `.blend` 也不能直接给游戏。

## 4. 其他可选但强烈建议的工具

| 工具 | 为什么 |
|---|---|
| **VS Code** + `YAML` / 自定义 `.tweak` 高亮 | 手写 tweak 时括号/逗号错误肉眼难查；你已有 VSCode（`E:\` 下有 `.vscode`） |
| **7-Zip** | 打包 Nexus zip、解别人的 mod 参考（当前未装） |
| **Notepad++ 或 VS Code 的 JSON 校验** | 本地化 json 少个逗号就整段失效 |
| **CET 控制台** | 快速刷车、传送到车旁，比跑车商快得多 |

## 5. 目录约定（建议）

```
E:\W Motors Lykan Hypersport\                        ← 本仓库（文档/模板/脚本）
E:\W Motors Lykan Hypersport\mod\w_lykan_hypersport\  ← WolvenKit 项目（.cpmodproj 在这）
E:\W Motors Lykan Hypersport\assets\blender\          ← .blend 源文件（不入包）
E:\W Motors Lykan Hypersport\assets\textures\         ← 原始贴图 png/tga
G:\WolvenKit-10.0.0-beta.2-nightly.2026-12-10\       ← WolvenKit 本体（9.1.1 备一份）
G:\WolvenKit\Depot\                                  ← Depot 缓存（Settings → Depot Path）
```

> 工具本体和 Depot 都在 G 盘，不占 C 盘；项目与素材在 E 盘。

**不要把 `.blend`、`.psd`、原始 png 打进 `.archive`**，会让包体从几十 MB 涨到几 GB。

## 6. 一次性的环境自检脚本

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\check-env.ps1
```

输出会逐项告诉你：游戏版本、四个框架插件版本、WolvenKit 是否存在、Blender 是否存在、本仓库模板是否齐全。
脚本刻意写成纯 ASCII，兼容本机默认的 **Windows PowerShell 5.1**（也兼容 PowerShell 7），不需要 pwsh。
