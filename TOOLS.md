# The 42 Claude add-ons from @creative_vaani's post

Source: https://www.instagram.com/p/DgpsrVdE9xD/ (7-slide carousel, "42 Things to Install in Claude")

The post doesn't publish the install commands; it asks you to comment "SETUP" to get them by DM.
The commands below come from each project's own README or official docs.
- ✅ = the repo exists and I copied the command from its README (checked 2026-12-08).
- ⚠️ = taken from official docs or from memory. Check it against the link before you run it.

Notation:
- `/plugin …` lines are typed **inside** Claude Code.
- `claude mcp add …` lines and every other command run in your normal terminal.
- Services marked "Connector" are added in claude.ai → Settings → Connectors (Claude Desktop and claude.ai), with no repo to download.

---

## Prerequisites (install these first)

```bash
# macOS (Homebrew)
brew install node python@3.12 uv git gh ffmpeg
npm install -g @anthropic-ai/claude-code
```

API keys you'll need for some items: OpenAI (Codex, GPT Image, Whisper API), Google AI Studio (Gemini / Nano Banana), Perplexity, Firecrawl, Apify, ElevenLabs. Higgsfield needs a paid Higgsfield plan.

---

## 1 · BUILD & TEST (8)

| # | Name | Role | Repo / link | Install |
|---|------|------|-------------|---------|
| 01 | **Superpowers** | Lead Planner | https://github.com/obra/superpowers ✅ | `/plugin marketplace add obra/superpowers-marketplace` then `/plugin install superpowers@superpowers-marketplace` |
| 02 | **gstack** | Dev Lead | https://github.com/garrytan/gstack ✅ | `git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack && cd ~/.claude/skills/gstack && ./setup` |
| 03 | **graphify** | Code Cartographer | https://github.com/safishamsi/graphify ✅ | `uv tool install graphifyy` then `graphify install`, then in Claude: `/graphify .` |
| 04 | **GitHub CLI** | Release Manager | https://github.com/cli/cli ✅ | `brew install gh` then `gh auth login` |
| 05 | **Vercel** | Launch Engineer | https://github.com/vercel/vercel ✅ | `npm i -g vercel` then `vercel login` (optional MCP: `claude mcp add --transport http vercel https://mcp.vercel.com` ⚠️) |
| 06 | **Playwright** | Test Pilot | https://github.com/microsoft/playwright-mcp ✅ | `claude mcp add playwright npx @playwright/mcp@latest` ⚠️ |
| 07 | **Codex** | Second Reviewer | https://github.com/openai/codex-plugin-cc ✅ | `npm install -g @openai/codex`, then `/plugin marketplace add openai/codex-plugin-cc` and `/plugin install codex@openai-codex` |
| 08 | **Claude HUD** | Session Monitor | https://github.com/jarrodwatts/claude-hud ✅ | `/plugin marketplace add jarrodwatts/claude-hud` then `/plugin install claude-hud@claude-hud` |

## 2 · DESIGN & ANIMATE (9)

| # | Name | Role | Repo / link | Install |
|---|------|------|-------------|---------|
| 09 | **Figma** | Design Partner | https://help.figma.com/hc/en-us/articles/32132100833559 ⚠️ | `claude mcp add --transport http figma https://mcp.figma.com/mcp` ⚠️ (or Figma connector) |
| 10 | **ui-ux-pro-max** | UX Lead | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill ✅ | `/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill` then `/plugin install ui-ux-pro-max@ui-ux-pro-max-skill` |
| 11 | **impeccable** | Style Guardian | https://github.com/pbakaus/impeccable ✅ | `/plugin marketplace add pbakaus/impeccable`, then install from `/plugin` (or `npx impeccable install`) |
| 12 | **taste-skill** | Taste Maker | https://github.com/Leonxlnx/taste-skill ✅ | `/plugin marketplace add Leonxlnx/taste-skill` then `/plugin install taste-skill@taste-skill` |
| 13 | **emil-design-eng** | Detail Designer | https://github.com/emilkowalski/skills ✅ (skill `emil-design-eng`) | `/plugin marketplace add emilkowalski/skills` then `/plugin install emil@emilkowalski` (or `npx skills@latest add emilkowalski/skills`) |
| 14 | **HyperFrames** | Motion Builder | https://github.com/heygen-com/hyperframes ✅ | `claude plugin marketplace add heygen-com/hyperframes` then `claude plugin install hyperframes@hyperframes` |
| 15 | **Remotion** | Video Engineer | https://github.com/remotion-dev/remotion + https://github.com/remotion-dev/skills ✅ | `npx skills add remotion-dev/skills` (new project: `npx create-video@latest --skills`) |
| 16 | **ffmpeg** | Video Editor | https://ffmpeg.org (mirror: https://github.com/FFmpeg/FFmpeg) | `brew install ffmpeg` |
| 17 | **Higgsfield** | B-roll Director | https://higgsfield.ai/creator-hub/help-center/integrations/how-do-i-connect-higgsfield-to-claude | Connector URL `https://mcp.higgsfield.ai/mcp` (paid plan); Claude Code: `claude mcp add --transport http higgsfield https://mcp.higgsfield.ai/mcp` ⚠️ |

## 3 · RESEARCH & SELL (8)

| # | Name | Role | Repo / link | Install |
|---|------|------|-------------|---------|
| 18 | **Perplexity** | Fact Finder | https://github.com/perplexityai/modelcontextprotocol ✅ | `claude mcp add perplexity -e PERPLEXITY_API_KEY=YOUR_KEY -- npx -y @perplexity-ai/mcp-server` ⚠️ |
| 19 | **Claude in Chrome** | Web Assistant | https://claude.ai/chrome | Install the Chrome extension, then run `claude --chrome` in Claude Code ⚠️ |
| 20 | **Firecrawl** | Site Reader | https://github.com/firecrawl/firecrawl-mcp-server ✅ | `claude mcp add firecrawl -e FIRECRAWL_API_KEY=YOUR_KEY -- npx -y firecrawl-mcp` ⚠️ |
| 21 | **Apify** | Data Scraper | https://github.com/apify/apify-mcp-server ✅ | `claude mcp add --transport http apify https://mcp.apify.com` ⚠️ |
| 22 | **last30days** | Trend Spotter | https://github.com/mvanhorn/last30days-skill ✅ | `/plugin marketplace add mvanhorn/last30days-skill` then `/plugin install last30days` |
| 23 | **Gemini** | Video Analyst | https://github.com/google-gemini/gemini-cli ✅ | `npm install -g @google/gemini-cli` ⚠️ |
| 24 | **humanizer** | Copy Editor | https://github.com/blader/humanizer ✅ | `/plugin marketplace add blader/humanizer` then `/plugin install humanizer@humanizer` |
| 25 | **Metricool** | Scheduler | https://metricool.com/metricool-mcp-claude/ (repo: metricool/mcp-metricool, not reachable when I checked) | Remote MCP `https://ai.metricool.com/mcp`: `claude mcp add --transport http metricool https://ai.metricool.com/mcp` ⚠️ |

## 4 · MAKE THE POSTS (8)

| # | Name | Role | Repo / link | Install |
|---|------|------|-------------|---------|
| 26 | **GPT Image** | Image Maker | https://platform.openai.com/docs/guides/image-generation | OpenAI API key, used from scripts. No single official Claude plugin |
| 27 | **Nano Banana** | Photo Retoucher | https://aistudio.google.com (Gemini image model) | Google AI Studio API key, used from scripts or the Gemini CLI |
| 28 | **ElevenLabs** | Voice Artist | https://github.com/elevenlabs/elevenlabs-mcp ✅ | `claude mcp add elevenlabs -e ELEVENLABS_API_KEY=YOUR_KEY -- uvx elevenlabs-mcp` ⚠️ |
| 29 | **Puppeteer** | Graphics Renderer | https://github.com/puppeteer/puppeteer ✅ | `npm i puppeteer` |
| 30 | **Google Drive** | Archivist | Connector | claude.ai → Settings → Connectors → Google Drive |
| 31 | **Granola** | Note Taker | https://granola.ai | Connector (claude.ai → Settings → Connectors → Granola) ⚠️ |
| 32 | **Whisper** | Transcriber | https://github.com/openai/whisper ✅ | `pip install -U openai-whisper` (needs ffmpeg) |
| 33 | **Python** | Data Analyst | https://python.org | `brew install python@3.12` |

## 5 · RUN THE OFFICE (9)

| # | Name | Role | Repo / link | Install |
|---|------|------|-------------|---------|
| 34 | **Notion** | Chief of Staff | https://github.com/makenotion/notion-mcp-server ✅ | `claude mcp add --transport http notion https://mcp.notion.com/mcp` ⚠️ (or Notion connector) |
| 35 | **Gmail** | Inbox Manager | Connector | claude.ai → Settings → Connectors → Gmail |
| 36 | **Google Calendar** | Diary Keeper | Connector | claude.ai → Settings → Connectors → Google Calendar |
| 37 | **Slack** | Team Messenger | Connector | claude.ai → Settings → Connectors → Slack |
| 38 | **Zapier** | Integrations Lead | https://zapier.com/mcp | Create your personal MCP URL at zapier.com/mcp, then `claude mcp add --transport http zapier <your-url>` ⚠️ |
| 39 | **caveman** | Token Saver | https://github.com/JuliusBrussee/caveman ✅ | `/plugin marketplace add JuliusBrussee/caveman` then `/plugin install caveman@caveman` |
| 40 | **find-skills** | Talent Scout | https://github.com/vercel-labs/skills ✅ (skill `find-skills`) | `npx skills add vercel-labs/skills --skill find-skills` ⚠️ (or run `npx skills find`) |
| 41 | **Node.js** | Script Runner | https://nodejs.org | `brew install node` |
| 42 | **Ollama** | Local Model Host | https://github.com/ollama/ollama ✅ | `brew install ollama` (or download from ollama.com) |

---

## Clone every GitHub repo at once

Run [`clone-claude-42-repos.sh`](clone-claude-42-repos.sh) to shallow-clone all 31 repos into `./claude-42-repos/`. You don't need these clones to install anything above; they're there so you can read the source.

Advice from the last slide: don't install all 42 at once. Start with the department you need. Every plugin, skill and MCP server adds to Claude's context and to your token use.
