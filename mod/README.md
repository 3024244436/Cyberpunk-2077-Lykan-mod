# WolvenKit 项目

## 当前状态（已建好，可直接用）

```
E:\W Motors Lykan Hypersport\mod\w_lykan_hypersport\
├── w_lykan_hypersport.cpmodproj     项目文件（XML）
├── .projectFiles\                   树状态缓存，可忽略
├── packed\                          打包输出（PACKED，打包前会被清空）
└── source\
    ├── archive\        ★ 要打进 .archive 的资源（ent/app/rig/mesh/mi/xbm）
    ├── resources\      控制文件（.xl / .tweak / .json 等文本资源）
    └── raw\            工作目录：.blend、贴图源文件、导出的中间文件（不打包）
```

### 三个目录的职责（官方定义）

| 目录 | Project Explorer 标签 | 作用 |
|---|---|---|
| `source\archive` | **Archive** | 会被打包进 `.archive`。你的 `.ent / .app / .rig / .mesh` 都放这里 |
| `source\resources` | **Resources** | 控制文件，镜像游戏目录结构。`.archive.xl`、`.tweak`、本地化 json 放这里 |
| `source\raw` | **Raw** | 脏工作区，**不打包**。`.blend`、原始 png、导出的 glb 放这里 |
| `packed` | **PACKED** | 内部部署目录，每次打包前被清空。**这是 .archive 的产物位置** |

> 常见误区：把 `.ent` 放进 `source\resources` 或把 `.tweak` 放进 `source\archive`。
> 前者的症状是"打包后游戏里没有这辆车"，后者是"包里多了一堆没用的文本文件"。

## 路径规划（照这个放）

```
source\archive\
└── w_lykan_hypersport\                 ← 前缀唯一，别用 base\
    └── vehicles\
        ├── w_lykan_body.ent
        ├── w_lykan_body.app
        ├── w_lykan_body.rig
        ├── w_lykan_deform.rig
        └── meshes\*.mesh

source\resources\
├── w_lykan_hypersport.archive.xl
└── w_lykan_hypersport\
    └── localization\en-us.json / zh-cn.json
```

打包后 archive 内的路径 = `w_lykan_hypersport\vehicles\w_lykan_body.ent`（**不带** `source\archive\`）。

## 打开资源不是双击文件

`.ent / .app` 在 Windows 资源管理器里没有文件关联，双击打不开是正常的。

正确方式：WolvenKit **Project Explorer** 顶部切到 `Archive` 标签 → 逐级展开 → **双击**文件。
`.app` 同理。

## 菜单速查（WolvenKit 10）

| 想做什么 | 入口 |
|---|---|
| 浏览游戏资源 | 左侧 **Asset Browser**，搜索或按目录翻 |
| 把游戏资源收进项目 | Asset Browser 右键 → `Add to Project`，目标选 `source\archive` 下对应目录 |
| 重命名并更新引用 | `F2`，勾 `Update references` |
| 复制游戏内路径 | 右键 → `Copy relative path`（改 ent/app 里的路径时必用） |
| 导入 glb / 贴图 | `Tools → Import`（glTF / Textures） |
| 打包 | `File → Pack` / `Tools → Pack`，产物在 `packed\` |
| 预览实体 | 打开 `.ent` → `Entity Preview` 标签 |

> 10.0 是 beta，菜单名可能略有差异；找不到就用 `Ctrl+F` 搜命令，或截图发我。

## 打包与部署

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ..\..\tools\build.ps1 -Deploy
```

脚本会全项目搜索最新 `.archive`（不绑死 `packed\`），复制到游戏 `archive\pc\mod\`，
并把 `src\tweaks\` 同步到游戏 `r6\tweaks\w_lykan_hypersport\`。

## 不要做的事

- ❌ 手改 `.cpmodproj`
- ❌ 把 `.blend` / `.psd` / 原始 png 放进 `source\archive`（会被打进包）
- ❌ 用 `base\vehicles\...` 这种原版路径（会和原版车、其他 mod 冲突）
- ❌ 在 Asset Browser 里直接改原版文件（先 Add to Project 再改）
