# Baton Chrome CDP Kit

用于 Baton 的 Chrome 浏览器远程控制工具包。

- Baton 主仓库：<https://github.com/xiongxionghk/Baton>
- 这个仓库解决两件事：
  1. 让 `chrome-cdp` 技能可以直接控制本机 Chrome
  2. 自动点击 Chrome 的“允许远程调试”弹窗，避免每次手点

## 核心文件（精简版）

| 文件 | 用途 |
|---|---|
| `ChromeAutoAllow.app` | 自动点击 Chrome 远程调试授权弹窗（主程序） |
| `chrome_auto_allow.swift` | `ChromeAutoAllow.app` 对应源码 |
| `SKILL.md` | Claude/技能入口说明 |
| `cdp.mjs` | Chrome CDP 实际执行脚本 |
| `README.md` | 使用说明 |

## 快速使用

### 1) 启动自动允许程序（先做）

1. 打开系统设置 → 隐私与安全性 → 辅助功能
2. 把 `ChromeAutoAllow.app` 加进去并打开授权
3. 双击运行 `ChromeAutoAllow.app`

### 2) 配置 chrome-cdp 技能文件

把 `SKILL.md` 和 `cdp.mjs` 放到您的技能目录（`cdp.mjs` 放在 `scripts/` 子目录）：

```bash
mkdir -p ~/.claude/skills/chrome-cdp/scripts
cp SKILL.md ~/.claude/skills/chrome-cdp/SKILL.md
cp cdp.mjs ~/.claude/skills/chrome-cdp/scripts/cdp.mjs
```

### 3) 连接测试

```bash
~/.claude/skills/chrome-cdp/scripts/cdp.mjs list
```

能看到打开的 Chrome 页面列表，就说明可用。

## 常用排查

```bash
# 看自动允许程序日志
cat ~/Library/Logs/chrome-auto-allow.log

# 看进程是否存在
ps aux | grep ChromeAutoAllow

# 停止自动允许程序
pkill -f ChromeAutoAllow
```
