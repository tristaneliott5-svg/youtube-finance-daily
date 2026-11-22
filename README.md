# YouTube 新闻视频日报

收集 NBC News、Yahoo Finance 和 CNBC 最近两天的公开视频。程序优先读取字幕，必要时由 Gemini 直接分析视频。生成的中文卡片保存在 `site/index.html`，发送记录保存在 `state.json`。

## GitHub Actions

工作流每天香港时间 12:00 运行，也可在 **Actions → Daily news video cards → Run workflow** 手动触发。手动运行会推送待发送的卡片。

在 **Settings → Secrets and variables → Actions** 设置仓库 Secrets `YOUTUBE_API_KEY`、`GEMINI_API_KEY`、`TELEGRAM_BOT_TOKEN`、`TELEGRAM_CHAT_ID`，并将仓库变量 `GEMINI_MODEL` 设为 `gemini-4-hydrogen`。

## 本地预览

用 Python 3.11 或更高版本安装依赖，在本地 `.env` 中配置 YouTube 和 Gemini 的环境变量，再预览一张卡片。预览模式不发送 Telegram 消息。

```bash
python -m pip install -r requirements.txt
python digest.py --preview --days 2 --limit 1
```
