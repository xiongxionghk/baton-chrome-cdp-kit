# Baton Chrome CDP Kit

给 Baton 配套用的一组 Chrome 浏览器控制文件。

## 包含什么

| 文件 | 用途 |
|---|---|
| `ChromeAutoAllow.app` | 自动点击 Chrome 远程调试授权弹窗（主程序） |
| `chrome_auto_allow.swift` | `ChromeAutoAllow.app` 对应源码 |
| `SKILL.md` | `chrome-cdp` 技能说明文件 |
| `scripts/cdp.mjs` | Chrome CDP 实际执行脚本 |
| `README.md` | 使用说明 |

## 怎么用

### 1）先启动自动允许程序

1. 打开系统设置 → 隐私与安全性 → 辅助功能
2. 把 `ChromeAutoAllow.app` 加进去并打开授权
3. 双击运行 `ChromeAutoAllow.app`

### 2）把技能文件放到 Claude 技能目录

```bash
mkdir -p ~/.claude/skills/chrome-cdp/scripts
cp SKILL.md ~/.claude/skills/chrome-cdp/SKILL.md
cp scripts/cdp.mjs ~/.claude/skills/chrome-cdp/scripts/cdp.mjs
```

### 3）测试是否可用

```bash
~/.claude/skills/chrome-cdp/scripts/cdp.mjs list
```

如果能看到打开的 Chrome 页面列表，就说明已经能用了。

## 常用排查

```bash
# 看自动允许程序日志
cat ~/Library/Logs/chrome-auto-allow.log

# 看进程是否存在
ps aux | grep ChromeAutoAllow

# 停止自动允许程序
pkill -f ChromeAutoAllow
```
