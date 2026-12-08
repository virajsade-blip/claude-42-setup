# claude-42-setup

A single command that installs the 42 Claude Code add-ons (plugins, skills, MCP servers and CLIs) from the "42 Things to Install in Claude" list, sorted into 5 groups: Build, Design, Grow, Make and Run.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | bash
```

Preview first (prints every command, changes nothing):

```bash
curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | bash -s -- --dry-run
```

Install only some groups:

```bash
curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | bash -s -- --only build,design
```

Pass API keys for the MCP servers that need them (servers without a key are skipped, so you can re-run later):

```bash
curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | PERPLEXITY_API_KEY=... FIRECRAWL_API_KEY=... ELEVENLABS_API_KEY=... ZAPIER_MCP_URL=... bash
```

## Requirements

- macOS with [Homebrew](https://brew.sh), or Linux with apt
- Claude Code is installed automatically if it's missing

## What gets installed

| Group | Items |
|---|---|
| Build | Superpowers, gstack, graphify, GitHub CLI, Vercel, Playwright MCP, Codex plugin, Claude HUD |
| Design | Figma MCP, ui-ux-pro-max, impeccable, taste-skill, emil-design-eng, HyperFrames, Remotion skills, ffmpeg, Higgsfield MCP |
| Grow | Perplexity MCP, Claude in Chrome*, Firecrawl MCP, Apify MCP, last30days, Gemini CLI, humanizer, Metricool MCP |
| Make | GPT Image*, Nano Banana*, ElevenLabs MCP, Puppeteer, Google Drive*, Granola*, Whisper, Python |
| Run | Notion MCP, Gmail*, Google Calendar*, Slack*, Zapier MCP, caveman, find-skills, Node.js, Ollama |

\* Manual step: either a claude.ai connector (Settings → Connectors), a browser extension, or an API key. The script prints a checklist of these at the end.

[TOOLS.md](TOOLS.md) lists each item with its repo link and the individual install command.

## After running

1. Start `claude`, run `/mcp` and sign in to Figma, Higgsfield, Apify, Metricool and Notion.
2. Run `vercel login`, `codex login` and `gh auth login`.
3. Work through the "Finish by hand" list the script printed.

## Notes

- Re-running is safe: anything already installed is skipped.
- Plugins and MCP servers are installed at user scope, so they work in every project.
- Each add-on adds to Claude's context and token use. You don't need all 42; `--only` installs just the groups you name.
- `clone-claude-42-repos.sh` shallow-clones the source of all 31 GitHub repos, if you want to read the code.
