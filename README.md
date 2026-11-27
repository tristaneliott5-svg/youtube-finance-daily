# YouTube Finance Daily

Build a Simplified Chinese news digest from the YouTube channels you choose. Each card includes a summary, key points, and a link to the original video.

## Run on Windows

1. Install Python 3.11 or later, then clone or download this repository and extract it to a folder.
2. Create a file named `.env` beside `digest.py`. Replace the example values below with your own. Enable the YouTube Data API v3 for the YouTube key. For a private Telegram chat, open the bot and press **Start** first.

   ```dotenv
   YOUTUBE_CHANNELS=@your-channel-handle
   YOUTUBE_API_KEY=your-youtube-key
   GEMINI_API_KEY=your-gemini-key
   GEMINI_MODEL=gemini-4-hydrogen
   TELEGRAM_BOT_TOKEN=your-bot-token
   TELEGRAM_CHAT_ID=your-chat-id
   ```

3. Double-click **运行日报.cmd**. On the first run, the launcher creates a virtual environment and installs the dependencies.
4. Choose **预览一条日报** to preview one pending video and open the local digest in your browser. Choose **发送一条到 Telegram** to send one card or **发送全部待处理视频** to send the backlog.
5. Use the log button to read `last-run.log` if a run fails. If a send ends with an uncertain delivery status, check the target chat before retrying.

From PowerShell in the project folder, the same launcher accepts `.\运行日报.cmd preview`, `.\运行日报.cmd send`, and `.\运行日报.cmd all`. Use `.\运行日报.cmd check` to check that the program loads.

## Run with GitHub Actions

1. Open **Settings → Secrets and variables → Actions**. Add repository secrets named `YOUTUBE_API_KEY`, `GEMINI_API_KEY`, `TELEGRAM_BOT_TOKEN`, and `TELEGRAM_CHAT_ID`.
2. Optionally set the repository variable `GEMINI_MODEL`. The workflow defaults to `gemini-4-hydrogen`. Allow the workflow to write repository contents so it can save delivery history.
3. Open **Actions → Daily news video cards → Run workflow** whenever you want a delivery. Enter one or more YouTube channel handles separated by commas. To reuse a list, save it as the repository variable `YOUTUBE_CHANNELS`. An entry in the run form overrides the saved list for that run.
4. Open the run to see discovery counts and delivery results. The workflow commits progress to `state.json` and the generated digest to `site/index.html`.

## Choose a recurring delivery time

The workflow starts in manual mode. To enable recurring delivery, save your channel list in the repository variable `YOUTUBE_CHANNELS`. In `.github/workflows/daily.yml`, add the following under `on:` alongside `workflow_dispatch:`. Replace both uppercase placeholders with your chosen UTC minute (0–59) and hour (0–23) before committing to the default branch.

```yaml
  schedule:
    - cron: "MINUTE HOUR * * *"
```

Remove the schedule block to return to manual delivery.

## How a video becomes a card

The script scans the last two days of uploads by default, skips live and upcoming streams, and selects videos longer than three minutes. Previously discovered videos can remain pending beyond the discovery window. Gemini summarizes available transcript text first and can analyze the video directly. If the primary model returns a server error, the script can retry using `gemini-3.1-flash-lite`.

A successful Telegram response supplies the message ID stored in `state.json`. Previewing a card leaves it eligible for delivery. Local and hosted runs have separate working copies of the state file, so using both to send can produce duplicates. To adjust the channel list, set `YOUTUBE_CHANNELS` to comma-separated handles in your local `.env` or use the GitHub run form for hosted runs.
