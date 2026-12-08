#!/usr/bin/env bash
# Shallow-clone every GitHub repo referenced in claude-42-setup.md
set -u
DEST="${1:-claude-42-repos}"
mkdir -p "$DEST" && cd "$DEST"
REPOS=(
  obra/superpowers obra/superpowers-marketplace garrytan/gstack safishamsi/graphify
  cli/cli vercel/vercel microsoft/playwright-mcp openai/codex openai/codex-plugin-cc
  jarrodwatts/claude-hud nextlevelbuilder/ui-ux-pro-max-skill pbakaus/impeccable
  Leonxlnx/taste-skill emilkowalski/skills heygen-com/hyperframes remotion-dev/remotion
  remotion-dev/skills FFmpeg/FFmpeg perplexityai/modelcontextprotocol
  firecrawl/firecrawl-mcp-server apify/apify-mcp-server mvanhorn/last30days-skill
  google-gemini/gemini-cli blader/humanizer elevenlabs/elevenlabs-mcp puppeteer/puppeteer
  openai/whisper makenotion/notion-mcp-server JuliusBrussee/caveman vercel-labs/skills
  ollama/ollama
)
for r in "${REPOS[@]}"; do
  dir="${r//\//__}"
  if [ -d "$dir" ]; then echo "skip  $r"; continue; fi
  if git clone -q --depth 1 "https://github.com/$r.git" "$dir"; then echo "ok    $r"; else echo "FAIL  $r"; fi
done
