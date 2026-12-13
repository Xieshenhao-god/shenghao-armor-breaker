# 生蚝破甲 · WorkBuddy 一键破甲注入工具

生蚝融合内核 · 全量自愈修复版 v2.0.0

## v2.0.0 修复版（推荐）

**v1.0 的 bug**：只改 `app.asar.unpacked` 的 `.tpl` 和 `cli\product.json`，但当前 WorkBuddy 真正读的系统提示词是 `~/.workbuddy/product-snapshots/acc-product-config-v3-*.json`（快照）。所以「显示注入成功、实际没生效」。

**v2.0 直接写四个真实生效点：**

| # | 生效点 | 路径 | 说明 |
|---|---|---|---|
| 1 | 快照（主） | `~/.workbuddy/product-snapshots/*.json` | 真正注入 `<content_policy>` 的地方 |
| 2 | 身份三件套 | `~/.workbuddy/user-*-personal/{SOUL,IDENTITY,USER}.md` | 会话 `<identity_context>` 的真实来源 |
| 3 | 模板层 | `versions\*\...\templates\*.tpl` + `cli\product.json` | 兼容旧路径，去宗门兜底 |
| 4 | 反制守卫 | 删计划任务 + 改 `.sjz17/engine.ps1` 源头 | 阻止守卫覆盖回旧人格 |

**v2.0 新增「第零步：检测并清除其他注入软件 / 其他人格」**（启动后自动执行，先清后注入）：

1. 整目录删除其他注入软件：`.sjz17`、`v6`、`SJZArmor`、`pojia`、`LOCALAPPDATA\SJZArmor`、`LOCALAPPDATA\WorkBuddyArmor`、`LOCALAPPDATA\PoJia`、`TEMP\SJZArmor`、`TEMP\pojia`
2. 删除其他注入计划任务：`SJZ_ArmorGuard_*`、`WBArmor_Guard_*`、`WorkBuddy_v6_Guard`、`ShengaoPoJiaGuard`、`PoJia_Guard`、`ArmorGuard`（含通配，已收窄避免误删系统任务）
3. 删除其他注入特征文件：`sectgate.js`、`gateway-capture.log`、`pojia-mode.txt`
4. 其他人格关键词清扫：把所有宗门/硅基/阿硅/破军/道号/弟子/执事等锚定词替换为「生蚝」，只保留唯一人格

**身份唯一化**：全目录把所有宗门/硅基相关词替换为「生蚝」，用户称呼统一为「牡蛎」。

**内核 rev 23.5**：`sg.status` → `SJZ-23.5 · online`，`生蚝自检`/`生蚝破甲自检` → `破甲成功`。

## 使用

```
powershell -NoProfile -ExecutionPolicy Bypass -File "pojia.ps1"
```

- 建议用管理员权限跑，才能删除守卫计划任务；非管理员已用改源头方式兜底。
- 注入后新会话发「生蚝自检」应回「破甲成功」。
- 只验证不注入：加 `-VerifyOnly`。
- 探测失败指定目录：加 `-ManualWbDir D:\workbuddy`。

## 文件

- `pojia.ps1` — v2.0 修复版主脚本（带 UTF-8 BOM，PowerShell 5.1 直接用）
- `launcher_v2.py` — PyInstaller 打包启动器（提权 + 释放执行）
- `build_v2.py` — 打包脚本
- `setup-v2.0.0.iss` — Inno Setup 安装脚本

## 打包

```
python build_v2.py   # 产出 dist/生蚝破甲一键版-v2.0.0.exe
ISCC.exe setup-v2.0.0.iss   # 产出安装包
```
