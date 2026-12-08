#!/usr/bin/env bash
# =============================================================================
#  install-claude-42.sh — installs the 42 Claude add-ons from @creative_vaani's
#  "42 Things to Install in Claude" post, on macOS (Homebrew) or Linux.
#
#  Usage:
#    ./install-claude-42.sh                       # install everything it can
#    ./install-claude-42.sh --only build,design   # just some departments
#    ./install-claude-42.sh --dry-run             # print commands, change nothing
#    ./install-claude-42.sh --clone-repos         # also shallow-clone all repos
#
#  Departments: build, design, grow, make, run
#
#  API keys: export any you have BEFORE running; MCP servers whose key is
#  missing are skipped (re-run later once you have the key):
#    PERPLEXITY_API_KEY  FIRECRAWL_API_KEY  ELEVENLABS_API_KEY
#    ZAPIER_MCP_URL      (your personal URL from https://zapier.com/mcp)
#
#  Safe to re-run: steps already done are skipped or simply re-applied.
#  Plugins and MCP servers are installed at *user* scope (all your projects).
#
#  One-liner:  curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | bash
#              curl -fsSL https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.sh | bash -s -- --dry-run
# =============================================================================
# Everything lives in main() so bash reads the whole file before running
# anything — required for `curl ... | bash` to be safe.
main() {
set -uo pipefail

ONLY="build,design,grow,make,run"
DRY=0
CLONE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --only) ONLY="$2"; shift 2 ;;
    --only=*) ONLY="${1#*=}"; shift ;;
    --dry-run) DRY=1; shift ;;
    --clone-repos) CLONE=1; shift ;;
    -h|--help) echo "Usage: install-claude-42.sh [--only build,design,grow,make,run] [--dry-run] [--clone-repos]"; exit 0 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

want() { [[ ",$ONLY," == *",$1,"* ]]; }

# ---------- output helpers ---------------------------------------------------
if [ -t 1 ]; then B=$'\e[1m'; G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; C=$'\e[36m'; N=$'\e[0m'; else B= G= Y= R= C= N=; fi
OK=(); SKIP=(); FAIL=(); MANUAL=()
section() { echo; echo "${B}${C}== $* ==${N}"; }
ok()   { OK+=("$1");   echo "  ${G}✔${N} $1"; }
skip() { SKIP+=("$1"); echo "  ${Y}↷${N} $1 ${Y}($2)${N}"; }
fail() { FAIL+=("$1"); echo "  ${R}✘${N} $1"; }
manual() { MANUAL+=("$1 — $2"); echo "  ${Y}✋${N} $1: $2"; }
have() { command -v "$1" >/dev/null 2>&1; }

# run "<label>" <command...>  — executes (or prints, in dry-run) and records result
run() {
  local label="$1"; shift
  if [ "$DRY" = 1 ]; then echo "  ${C}\$${N} $*"; OK+=("$label (dry-run)"); return 0; fi
  if "$@" >/tmp/install-claude-42.log 2>&1; then ok "$label"; else
    fail "$label"; sed 's/^/      /' /tmp/install-claude-42.log | tail -5; return 1; fi
}

OS="$(uname -s)"
pkg() {  # pkg <label> <brew-formula> [apt-package]
  local label="$1" formula="$2" apt="${3:-$2}"
  if have brew; then run "$label" brew install "$formula"
  elif have apt-get; then run "$label" sudo apt-get install -y "$apt"
  else skip "$label" "no brew/apt — install manually"; fi
}

# plugin <label> <marketplace-repo> <plugin@marketplace>
plugin() {
  local label="$1" repo="$2" spec="$3"
  if [ "$DRY" = 1 ]; then
    echo "  ${C}\$${N} claude plugin marketplace add $repo && claude plugin install $spec"
    OK+=("$label (dry-run)"); return; fi
  claude plugin marketplace add "$repo" >/tmp/install-claude-42.log 2>&1 || true   # ok if already added
  run "$label" claude plugin install "$spec"
}

mcp_exists() { [ "$DRY" = 0 ] && claude mcp get "$1" >/dev/null 2>&1; }
# mcp_http <label> <name> <url>
mcp_http() {
  if mcp_exists "$2"; then skip "$1" "already configured"; return; fi
  run "$1" claude mcp add --scope user --transport http "$2" "$3"
}
# mcp_stdio <label> <name> <ENV_VAR or -> -- <command...>
mcp_stdio() {
  local label="$1" name="$2" var="$3"; shift 4   # drops the "--"
  if mcp_exists "$name"; then skip "$label" "already configured"; return; fi
  if [ "$var" != "-" ]; then
    if [ -z "${!var:-}" ]; then skip "$label" "set $var and re-run"; return; fi
    run "$label" claude mcp add --scope user "$name" -e "$var=${!var}" -- "$@"
  else
    run "$label" claude mcp add --scope user "$name" -- "$@"
  fi
}

# =============================================================================
section "0 · Prerequisites"
# =============================================================================
if [ "$OS" = Darwin ] && ! have brew; then
  echo "  Homebrew not found. Install it first:  https://brew.sh"; exit 1
fi
if have node;    then ok "Node.js (41) — already installed"; else pkg "Node.js (41)" node nodejs; fi
if have python3; then ok "Python (33) — already installed";  else pkg "Python (33)" python@3.12 python3; fi
have uv     || pkg "uv (Python tool runner)" uv uv
have git    || pkg "git" git
have claude || run "Claude Code CLI" npm install -g @anthropic-ai/claude-code
if [ "$DRY" = 0 ] && ! have claude; then echo "${R}Claude Code CLI unavailable — aborting.${N}"; exit 1; fi

# =============================================================================
if want build; then section "1 · BUILD & TEST"
# =============================================================================
  plugin "01 Superpowers" obra/superpowers-marketplace superpowers@superpowers-marketplace

  if [ -d "$HOME/.claude/skills/gstack" ]; then skip "02 gstack" "already in ~/.claude/skills/gstack"
  else run "02 gstack" bash -c 'git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack && cd ~/.claude/skills/gstack && ./setup'; fi

  if have graphify; then skip "03 graphify CLI" "already installed"; else run "03 graphify CLI" uv tool install graphifyy; fi
  run "03 graphify → Claude Code" bash -c 'export PATH="$HOME/.local/bin:$PATH"; graphify install'

  have gh || pkg "04 GitHub CLI" gh gh
  have gh && [ "$DRY" = 0 ] && { gh auth status >/dev/null 2>&1 || manual "04 GitHub CLI" "run: gh auth login"; }

  have vercel || run "05 Vercel CLI" npm install -g vercel
  manual "05 Vercel" "run: vercel login"

  mcp_stdio "06 Playwright MCP" playwright - -- npx @playwright/mcp@latest

  have codex || run "07 Codex CLI" npm install -g @openai/codex
  plugin "07 Codex plugin" openai/codex-plugin-cc codex@openai-codex
  manual "07 Codex" "run: codex login   (OpenAI account / API key)"

  plugin "08 Claude HUD" jarrodwatts/claude-hud claude-hud@claude-hud
fi

# =============================================================================
if want design; then section "2 · DESIGN & ANIMATE"
# =============================================================================
  mcp_http "09 Figma MCP" figma https://mcp.figma.com/mcp
  plugin "10 ui-ux-pro-max"   nextlevelbuilder/ui-ux-pro-max-skill ui-ux-pro-max@ui-ux-pro-max-skill
  plugin "11 impeccable"      pbakaus/impeccable                   impeccable@impeccable
  plugin "12 taste-skill"     Leonxlnx/taste-skill                 taste-skill@taste-skill
  plugin "13 emil-design-eng" emilkowalski/skills                  emil@emilkowalski
  plugin "14 HyperFrames"     heygen-com/hyperframes               hyperframes@hyperframes
  run    "15 Remotion skills" npx -y skills add remotion-dev/skills -g -a claude-code -y
  if have ffmpeg; then skip "16 ffmpeg" "already installed"; else pkg "16 ffmpeg" ffmpeg ffmpeg; fi
  mcp_http "17 Higgsfield MCP" higgsfield https://mcp.higgsfield.ai/mcp
fi

# =============================================================================
if want grow; then section "3 · RESEARCH & SELL"
# =============================================================================
  mcp_stdio "18 Perplexity MCP" perplexity PERPLEXITY_API_KEY -- npx -y @perplexity-ai/mcp-server
  manual "19 Claude in Chrome" "install the extension from https://claude.ai/chrome, then start Claude Code with: claude --chrome"
  mcp_stdio "20 Firecrawl MCP" firecrawl FIRECRAWL_API_KEY -- npx -y firecrawl-mcp
  mcp_http  "21 Apify MCP" apify https://mcp.apify.com
  plugin "22 last30days" mvanhorn/last30days-skill last30days@last30days-skill
  have gemini || run "23 Gemini CLI" npm install -g @google/gemini-cli
  plugin "24 humanizer" blader/humanizer humanizer@humanizer
  mcp_http "25 Metricool MCP" metricool https://ai.metricool.com/mcp
fi

# =============================================================================
if want make; then section "4 · MAKE THE POSTS"
# =============================================================================
  manual "26 GPT Image"   "get an OpenAI API key (platform.openai.com) and export OPENAI_API_KEY"
  manual "27 Nano Banana" "get a Google AI Studio key (aistudio.google.com) and export GEMINI_API_KEY"
  mcp_stdio "28 ElevenLabs MCP" elevenlabs ELEVENLABS_API_KEY -- uvx elevenlabs-mcp
  run "29 Puppeteer" npm install -g puppeteer
  manual "30 Google Drive" "claude.ai → Settings → Connectors → Google Drive"
  manual "31 Granola"      "claude.ai → Settings → Connectors → Granola"
  if have whisper; then skip "32 Whisper" "already installed"; else run "32 Whisper" uv tool install openai-whisper; fi
  # 33 Python handled in prerequisites
fi

# =============================================================================
if want run; then section "5 · RUN THE OFFICE"
# =============================================================================
  mcp_http "34 Notion MCP" notion https://mcp.notion.com/mcp
  manual "35 Gmail"           "claude.ai → Settings → Connectors → Gmail"
  manual "36 Google Calendar" "claude.ai → Settings → Connectors → Google Calendar"
  manual "37 Slack"           "claude.ai → Settings → Connectors → Slack"
  if [ -n "${ZAPIER_MCP_URL:-}" ]; then mcp_http "38 Zapier MCP" zapier "$ZAPIER_MCP_URL"
  else skip "38 Zapier MCP" "create a URL at https://zapier.com/mcp, set ZAPIER_MCP_URL, re-run"; fi
  plugin "39 caveman" JuliusBrussee/caveman caveman@caveman
  run "40 find-skills" npx -y skills add vercel-labs/skills --skill find-skills -g -a claude-code -y
  # 41 Node.js handled in prerequisites
  if have ollama; then skip "42 Ollama" "already installed"
  elif [ "$OS" = Darwin ]; then pkg "42 Ollama" ollama
  else run "42 Ollama" bash -c 'curl -fsSL https://ollama.com/install.sh | sh'; fi
fi

# =============================================================================
if [ "$CLONE" = 1 ]; then section "Cloning source repos → ./claude-42-repos"
# =============================================================================
  mkdir -p claude-42-repos
  for r in obra/superpowers garrytan/gstack safishamsi/graphify cli/cli vercel/vercel \
           microsoft/playwright-mcp openai/codex openai/codex-plugin-cc jarrodwatts/claude-hud \
           nextlevelbuilder/ui-ux-pro-max-skill pbakaus/impeccable Leonxlnx/taste-skill \
           emilkowalski/skills heygen-com/hyperframes remotion-dev/remotion remotion-dev/skills \
           perplexityai/modelcontextprotocol firecrawl/firecrawl-mcp-server apify/apify-mcp-server \
           mvanhorn/last30days-skill google-gemini/gemini-cli blader/humanizer \
           elevenlabs/elevenlabs-mcp puppeteer/puppeteer openai/whisper \
           makenotion/notion-mcp-server JuliusBrussee/caveman vercel-labs/skills ollama/ollama; do
    d="claude-42-repos/${r//\//__}"
    [ -d "$d" ] && { skip "clone $r" "exists"; continue; }
    run "clone $r" git clone -q --depth 1 "https://github.com/$r.git" "$d"
  done
fi

# =============================================================================
section "Summary"
# =============================================================================
echo "  ${G}done:${N} ${#OK[@]}   ${Y}skipped:${N} ${#SKIP[@]}   ${R}failed:${N} ${#FAIL[@]}"
[ ${#FAIL[@]} -gt 0 ] && { echo; echo "${R}Failed:${N}"; printf '  - %s\n' "${FAIL[@]}"; }
[ ${#SKIP[@]} -gt 0 ] && { echo; echo "${Y}Skipped:${N}"; printf '  - %s\n' "${SKIP[@]}"; }
if [ ${#MANUAL[@]} -gt 0 ]; then
  echo; echo "${B}Finish by hand:${N}"; printf '  - %s\n' "${MANUAL[@]}"
fi
echo
echo "Next: start ${B}claude${N} and run ${B}/mcp${N} to sign in to the HTTP servers"
echo "(Figma, Higgsfield, Apify, Metricool, Notion), and ${B}/plugin${N} to see your plugins."
}

main "$@"
