# Unified IM Hub v0.1（本地统一 IM 桌面中控软件）

运行在 `127.0.0.1:18900` 的**独立 Windows 桌面软件**与多窗口隔离本地中控平台，供 **DSH** 与 **Antigravity (AGY)** 共同接入，内置自包含便携运行环境（`runtime/`），在不干扰现有 QQ / NapCat / Clash 进程的前提下提供：

1. **独立桌面客户端 + 系统托盘 + 开机自启**：
   - 使用目录内置的便携版 Electron (`runtime/electron/UnifiedIMHub.exe`) 与 Node.js (`runtime/node/node.exe`)，**无需依赖系统全局 Node**，并配有独立配置目录 `data/desktop-profile/`。
   - 启动自动通过内存一次性 IPC 配对码完成免输码解锁；关闭窗口自动最小化到系统托盘；可在软件内「运维检查 → 桌面软件与环境快照」或托盘右键菜单随时开关**开机默认运行**与**静默启动到托盘 (`--minimized`)**。
2. **环境自包含打包与防炸保护**：
   - `runtime/` 内完整封装了 Node.js `v22.23.5`、Electron `43.3.0` 与 **374 张离线表情包镜像**（`runtime/bundled-stickers/`）。当外部插件目录变动或缺失时自动按源无缝降级到离线镜像，不中断表情能力。
   - `data/config.json` 自动生成 `.bak` 备份并在意外损坏时自动恢复；支持一键生成脱敏环境快照（`backups/snapshot-*`，不含任何密钥/密码，自动保留最新 20 份及 `initial-v0.1`）。
3. **5 维健康监控、断联告警与实时可视化登录**：
   - 分别监测 `PROCESS | WEBUI | QQ LOGIN | TRANSPORT | IDENTITY`，保留 OneBot `online: null` 不确定态。
   - 服务端自动读取各 NapCat 实例的 `config/webui.json` 完成鉴权（原始 Token 永不下发浏览器或日志），支持实时二维码、**实时刷新在线状态与一键快捷登录**、以及**仅内存提交、绝不落盘的临时账密登录**。
4. **多窗口硬隔离与独立人设 CRUD**：
   - 支持 DSH 多窗口（小汐 / 栖迟 / 知微）与 AGY（极其猫）创建/编辑/删除独立绑定与互不可见的独立人设；每个窗口拥有独立作用域 Bearer Token（磁盘仅存 SHA-256 哈希），统一通过 `/api/v1/self/*` 读写自己的人设、查询自己绑定的 QQ 状态与发送消息。
5. **安全长文分段与节流发送引擎**：
   - 段落 → 括号感知句子 → 代码块/URL/码点安全拆段，`reply`/`@` 仅挂第 1 段，按账号节流、按会话保序，显式状态机（`QUEUED -> SENDING -> CONFIRMED | FAILED | UNKNOWN`），断链不确定时立即隔离中止后续分片，绝不盲目重发。

## 快速启动

### 方式一：独立桌面软件（推荐）
- 双击桌面快捷方式 **`Unified IM Hub`**（或开始菜单中的 `Unified IM Hub`）
- 或双击目录内的 **`D:\qq软件汇总\启动软件.vbs`**（无黑框静默启动；支持传参 `--minimized` 静默进托盘）
- 调试排障可运行 **`D:\qq软件汇总\UnifiedIMHub.cmd`**（查看控制台日志，同样只用内置便携运行时）

> 退出桌面软件只会关闭由它自己拉起的本地中控后端，**绝不会**关闭正在运行的 QQ / NapCat / DSH / Clash 进程。

### 方式二：浏览器模式（备选）
双击 `start-hub.bat`（或运行 `start-hub.bat --open` 自动在浏览器打开并携带一次性配对码解锁），或在 PowerShell 中执行：

```powershell
Set-Location 'D:\qq软件汇总'
npm.cmd start
```

访问 `http://127.0.0.1:18900`，输入终端打印的 **本次启动临时解锁码**（如 `XXXX-XXXX`）即可解锁控制面板。

## 环境打包与开发测试命令（PowerShell）

```powershell
Set-Location 'D:\qq软件汇总'
npm.cmd run typecheck
npm.cmd run build
npm.cmd test

# 重新同步便携运行时（Node + Electron + 374 离线表情镜像 + initial-v0.1 快照）
.\runtime\node\node.exe .\scripts\bundle-runtime.mjs
```

## 统一客户端作用域接口（DSH / AGY 通用）

在总控台「窗口绑定与独立人设」页创建或轮换窗口 Token 后，使用 `Authorization: Bearer <windowToken>` 调用：

- `GET  /api/v1/self/profile` — 读取当前窗口绑定与配置
- `GET  /api/v1/self/persona` — 读取当前窗口独立人设
- `PUT  /api/v1/self/persona` — 创建或更新当前窗口独立人设
- `DELETE /api/v1/self/persona` — 清空当前窗口独立人设
- `GET  /api/v1/self/bot/health` — 查询当前窗口绑定 QQ 的 5 维健康态（严禁越权查其他账号）
- `POST /api/v1/self/send` — 经当前窗口绑定 QQ 执行分段节流发送（支持 `dryRun: true` 预览；受白名单 fail-closed 保护）
- `GET  /api/v1/stickers/search` — 搜索统一表情目录
- `POST /api/v1/stickers/pick` — 0 视觉 Token 挑选表情（返回 `:alias:`、`fileUri`、`agyMarkdown`）

## 安全基线

- 强制仅监听 `127.0.0.1`，拒绝非本机 `Host` / `Origin`（防 DNS Rebinding 与跨站请求），所有 `/api/*` JSON 响应强制 `Cache-Control: no-store`。
- 浏览器/桌面管理端使用 `HttpOnly; SameSite=Strict` 会话 Cookie + `X-CSRF-Token`，URL 永不携带持久凭证；桌面壳严格启用 `contextIsolation: true`、`nodeIntegration: false`、`sandbox: true` 与导航白名单。
- 窗口 Bearer Token 仅在创建/轮换时单次返回，磁盘 `data/secrets.json` 仅存 SHA-256 哈希；环境快照仅导出脱敏配置，绝不包含 `secrets.json` 或任何密码。
- 开机自启仅写入当前用户注册表 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run\UnifiedIMHub`，且严格校验指向本目录打包的 `runtime\electron\UnifiedIMHub.exe`。
