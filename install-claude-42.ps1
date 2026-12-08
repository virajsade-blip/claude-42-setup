# =============================================================================
#  install-claude-42.ps1 - Windows installer for the 42 Claude Code add-ons
#  (PowerShell 5.1+ / Windows 10-11, uses winget)
#
#  One-liner (PowerShell):
#    irm https://raw.githubusercontent.com/virajsade-blip/claude-42-setup/main/install-claude-42.ps1 | iex
#
#  Options are environment variables (set them first, in the same window):
#    $env:C42_DRYRUN = "1"              # print commands, change nothing
#    $env:C42_ONLY   = "build,design"   # only some departments
#    $env:C42_CLONE  = "1"              # also shallow-clone all source repos
#  API keys (MCP servers without their key are skipped; re-run later):
#    $env:PERPLEXITY_API_KEY  $env:FIRECRAWL_API_KEY  $env:ELEVENLABS_API_KEY
#    $env:ZAPIER_MCP_URL      (your personal URL from https://zapier.com/mcp)
#
#  If you download the file instead:  .\install-claude-42.ps1 -DryRun -Only build,design
#
#  Safe to re-run. Plugins and MCP servers are installed at user scope.
# =============================================================================

function Install-Claude42 {
    param([object[]]$CliArgs)

    $ErrorActionPreference = 'Continue'
    # Only this PowerShell process: lets npm/npx shims run under a strict policy.
    try { Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force } catch {}

    # ---------- options ------------------------------------------------------
    $Only  = 'build,design,grow,make,run'
    $Dry   = $false
    $Clone = $false
    if ($env:C42_ONLY)       { $Only  = $env:C42_ONLY }
    if ($env:C42_DRYRUN -eq '1') { $Dry = $true }
    if ($env:C42_CLONE  -eq '1') { $Clone = $true }
    for ($i = 0; $i -lt $CliArgs.Count; $i++) {
        switch -Regex ($CliArgs[$i]) {
            '^-+dry-?run$'     { $Dry = $true }
            '^-+clone-?repos$' { $Clone = $true }
            '^-+only$'         { $i++; $Only = ($CliArgs[$i] -join ',') }
            '^-+(h|help)$'     { Write-Host 'Usage: install-claude-42.ps1 [-Only build,design,grow,make,run] [-DryRun] [-CloneRepos]'; return }
        }
    }
    $Depts = $Only.ToLower().Split(',') | ForEach-Object { $_.Trim() }
    function Want($d) { return ($Depts -contains $d) }

    # ---------- output helpers -----------------------------------------------
    $S = @{ Ok = @(); Skip = @(); Fail = @(); Manual = @() }
    function Section($t) { Write-Host ''; Write-Host "== $t ==" -ForegroundColor Cyan }
    function Ok($l)      { $S.Ok += $l;   Write-Host "  [OK]   $l" -ForegroundColor Green }
    function Skip($l,$w) { $S.Skip += $l; Write-Host "  [SKIP] $l ($w)" -ForegroundColor Yellow }
    function Fail($l,$w) { $S.Fail += $l; Write-Host "  [FAIL] $l $w" -ForegroundColor Red }
    function Manual($l,$w) { $S.Manual += "$l - $w"; Write-Host "  [TODO] ${l}: $w" -ForegroundColor Yellow }

    function Update-PathNow {
        $m = [Environment]::GetEnvironmentVariable('Path', 'Machine')
        $u = [Environment]::GetEnvironmentVariable('Path', 'User')
        $extra = @("$env:APPDATA\npm", "$env:USERPROFILE\.local\bin", "$env:LOCALAPPDATA\Programs\Ollama")
        $env:Path = (@($m, $u) + $extra | Where-Object { $_ }) -join ';'
    }
    # Resolve a real executable (.exe/.cmd), never a .ps1 shim: keeps '--' and
    # other arguments intact when calling native tools.
    function Exe($name) {
        $c = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($c) { return $c.Source } else { return $null }
    }
    function Have($name) { return [bool](Exe $name) }
    # Windows ships a fake python.exe (App Execution Alias) that opens the Store.
    function HavePython {
        if (Have 'py') { return $true }
        $p = Exe 'python'
        return ($p -and ($p -notlike '*\WindowsApps\*'))
    }

    # Step "<label>" <exe> <args...>
    function Step {
        param([string]$Label, [string]$Name, [string[]]$A = @())
        if ($Dry) { Write-Host "  > $Name $($A -join ' ')" -ForegroundColor DarkCyan; $S.Ok += "$Label (dry-run)"; return }
        $path = Exe $Name
        if (-not $path) { Fail $Label "($Name not found on PATH)"; return }
        $global:LASTEXITCODE = 0
        & $path @A | Out-Host
        if ($LASTEXITCODE -eq 0) { Ok $Label } else { Fail $Label "(exit code $LASTEXITCODE)" }
    }

    function WingetInstall($label, $id) {
        if ($Dry) { Step $label 'winget' @('install', '--id', $id, '-e'); return }
        Step $label 'winget' @('install', '--id', $id, '-e', '--silent', '--accept-source-agreements', '--accept-package-agreements')
        Update-PathNow
    }

    # Plugin "<label>" <marketplace-repo> <plugin@marketplace>
    function Plugin($label, $repo, $spec) {
        if (-not $Dry) {
            $c = Exe 'claude'
            if ($c) { & $c plugin marketplace add $repo *> $null }   # fine if already added
        } else { Write-Host "  > claude plugin marketplace add $repo" -ForegroundColor DarkCyan }
        Step $label 'claude' @('plugin', 'install', $spec)
    }

    function McpExists($name) {
        if ($Dry) { return $false }
        $c = Exe 'claude'; if (-not $c) { return $false }
        $global:LASTEXITCODE = 0
        & $c mcp get $name *> $null
        return ($LASTEXITCODE -eq 0)
    }
    function McpHttp($label, $name, $url) {
        if (McpExists $name) { Skip $label 'already configured'; return }
        Step $label 'claude' @('mcp', 'add', '--scope', 'user', '--transport', 'http', $name, $url)
    }
    # McpStdio "<label>" <name> <ENV_VAR or ''> <command args...>
    # On native Windows, npx-based servers must be wrapped in "cmd /c".
    function McpStdio {
        param([string]$Label, [string]$Name, [string]$Var, [string[]]$Cmd)
        if (McpExists $Name) { Skip $Label 'already configured'; return }
        $a = @('mcp', 'add', '--scope', 'user', $Name)
        if ($Var) {
            $val = [Environment]::GetEnvironmentVariable($Var)
            if (-not $val) { Skip $Label "set `$env:$Var and re-run"; return }
            $a += @('-e', "$Var=$val")
        }
        $a += @('--') + $Cmd
        Step $Label 'claude' $a
    }

    # =========================================================================
    Section '0 - Prerequisites'
    # =========================================================================
    if (-not (Have 'winget')) {
        Write-Host '  winget not found. Install "App Installer" from the Microsoft Store, then re-run.' -ForegroundColor Red
        return
    }
    Update-PathNow
    if (Have 'git')     { Ok 'Git - already installed' }         else { WingetInstall 'Git (needed by Claude Code on Windows)' 'Git.Git' }
    if (Have 'node')    { Ok 'Node.js (41) - already installed' } else { WingetInstall 'Node.js (41)' 'OpenJS.NodeJS.LTS' }
    if (HavePython)     { Ok 'Python (33) - already installed' }  else { WingetInstall 'Python (33)' 'Python.Python.3.12' }
    if (Have 'uv')      { Ok 'uv - already installed' }           else { WingetInstall 'uv (Python tool runner)' 'astral-sh.uv' }
    if (Have 'claude') { Ok 'Claude Code - already installed' }
    elseif ($Dry) { Write-Host '  > irm https://claude.ai/install.ps1 | iex' -ForegroundColor DarkCyan }
    else {
        try { Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression; Update-PathNow } catch {}
        if (Have 'claude') { Ok 'Claude Code' } else { Fail 'Claude Code' '(installer did not put claude on PATH)' }
    }
    if (-not $Dry -and -not (Have 'claude')) {
        Write-Host '  Claude Code is not available - close this window, open a new PowerShell, and re-run.' -ForegroundColor Red
        return
    }

    # =========================================================================
    if (Want 'build') { Section '1 - BUILD & TEST'
    # =========================================================================
        Plugin '01 Superpowers' 'obra/superpowers-marketplace' 'superpowers@superpowers-marketplace'
        # gstack's ./setup is a bash script; on Windows use its plugin + in-Claude setup
        Plugin '02 gstack' 'garrytan/gstack' 'gstack@gstack'
        Manual '02 gstack' 'inside Claude Code run: /gstack:gstack-setup  (builds its tools; needs Bun)'
        if (Have 'graphify') { Skip '03 graphify CLI' 'already installed' } else { Step '03 graphify CLI' 'uv' @('tool', 'install', 'graphifyy'); Update-PathNow }
        Step '03 graphify -> Claude Code' 'graphify' @('install')
        if (Have 'gh') { Skip '04 GitHub CLI' 'already installed' } else { WingetInstall '04 GitHub CLI' 'GitHub.cli' }
        Manual '04 GitHub CLI' 'run: gh auth login'
        if (Have 'vercel') { Skip '05 Vercel CLI' 'already installed' } else { Step '05 Vercel CLI' 'npm' @('install', '-g', 'vercel') }
        Manual '05 Vercel' 'run: vercel login'
        McpStdio '06 Playwright MCP' 'playwright' '' @('cmd', '/c', 'npx', '-y', '@playwright/mcp@latest')
        if (Have 'codex') { Skip '07 Codex CLI' 'already installed' } else { Step '07 Codex CLI' 'npm' @('install', '-g', '@openai/codex') }
        Plugin '07 Codex plugin' 'openai/codex-plugin-cc' 'codex@openai-codex'
        Manual '07 Codex' 'run: codex login  (OpenAI account / API key)'
        Plugin '08 Claude HUD' 'jarrodwatts/claude-hud' 'claude-hud@claude-hud'
    }

    # =========================================================================
    if (Want 'design') { Section '2 - DESIGN & ANIMATE'
    # =========================================================================
        McpHttp '09 Figma MCP' 'figma' 'https://mcp.figma.com/mcp'
        Plugin '10 ui-ux-pro-max'   'nextlevelbuilder/ui-ux-pro-max-skill' 'ui-ux-pro-max@ui-ux-pro-max-skill'
        Plugin '11 impeccable'      'pbakaus/impeccable'                   'impeccable@impeccable'
        Plugin '12 taste-skill'     'Leonxlnx/taste-skill'                 'taste-skill@taste-skill'
        Plugin '13 emil-design-eng' 'emilkowalski/skills'                  'emil@emilkowalski'
        Plugin '14 HyperFrames'     'heygen-com/hyperframes'               'hyperframes@hyperframes'
        Step '15 Remotion skills' 'npx' @('-y', 'skills', 'add', 'remotion-dev/skills', '-g', '-a', 'claude-code', '-y')
        if (Have 'ffmpeg') { Skip '16 ffmpeg' 'already installed' } else { WingetInstall '16 ffmpeg' 'Gyan.FFmpeg' }
        McpHttp '17 Higgsfield MCP' 'higgsfield' 'https://mcp.higgsfield.ai/mcp'
    }

    # =========================================================================
    if (Want 'grow') { Section '3 - RESEARCH & SELL'
    # =========================================================================
        McpStdio '18 Perplexity MCP' 'perplexity' 'PERPLEXITY_API_KEY' @('cmd', '/c', 'npx', '-y', '@perplexity-ai/mcp-server')
        Manual '19 Claude in Chrome' 'install the extension from https://claude.ai/chrome, then start Claude Code with: claude --chrome'
        McpStdio '20 Firecrawl MCP' 'firecrawl' 'FIRECRAWL_API_KEY' @('cmd', '/c', 'npx', '-y', 'firecrawl-mcp')
        McpHttp '21 Apify MCP' 'apify' 'https://mcp.apify.com'
        Plugin '22 last30days' 'mvanhorn/last30days-skill' 'last30days@last30days-skill'
        if (Have 'gemini') { Skip '23 Gemini CLI' 'already installed' } else { Step '23 Gemini CLI' 'npm' @('install', '-g', '@google/gemini-cli') }
        Plugin '24 humanizer' 'blader/humanizer' 'humanizer@humanizer'
        McpHttp '25 Metricool MCP' 'metricool' 'https://ai.metricool.com/mcp'
    }

    # =========================================================================
    if (Want 'make') { Section '4 - MAKE THE POSTS'
    # =========================================================================
        Manual '26 GPT Image'   'get an OpenAI API key (platform.openai.com) and set OPENAI_API_KEY'
        Manual '27 Nano Banana' 'get a Google AI Studio key (aistudio.google.com) and set GEMINI_API_KEY'
        McpStdio '28 ElevenLabs MCP' 'elevenlabs' 'ELEVENLABS_API_KEY' @('uvx', 'elevenlabs-mcp')
        Step '29 Puppeteer' 'npm' @('install', '-g', 'puppeteer')
        Manual '30 Google Drive' 'claude.ai > Settings > Connectors > Google Drive'
        Manual '31 Granola'      'claude.ai > Settings > Connectors > Granola'
        if (Have 'whisper') { Skip '32 Whisper' 'already installed' } else { Step '32 Whisper' 'uv' @('tool', 'install', 'openai-whisper') }
        # 33 Python: prerequisites
    }

    # =========================================================================
    if (Want 'run') { Section '5 - RUN THE OFFICE'
    # =========================================================================
        McpHttp '34 Notion MCP' 'notion' 'https://mcp.notion.com/mcp'
        Manual '35 Gmail'           'claude.ai > Settings > Connectors > Gmail'
        Manual '36 Google Calendar' 'claude.ai > Settings > Connectors > Google Calendar'
        Manual '37 Slack'           'claude.ai > Settings > Connectors > Slack'
        if ($env:ZAPIER_MCP_URL) { McpHttp '38 Zapier MCP' 'zapier' $env:ZAPIER_MCP_URL }
        else { Skip '38 Zapier MCP' 'create a URL at https://zapier.com/mcp, set $env:ZAPIER_MCP_URL, re-run' }
        Plugin '39 caveman' 'JuliusBrussee/caveman' 'caveman@caveman'
        Step '40 find-skills' 'npx' @('-y', 'skills', 'add', 'vercel-labs/skills', '--skill', 'find-skills', '-g', '-a', 'claude-code', '-y')
        # 41 Node.js: prerequisites
        if (Have 'ollama') { Skip '42 Ollama' 'already installed' } else { WingetInstall '42 Ollama' 'Ollama.Ollama' }
    }

    # =========================================================================
    if ($Clone) { Section 'Cloning source repos -> .\claude-42-repos'
    # =========================================================================
        New-Item -ItemType Directory -Force -Path 'claude-42-repos' | Out-Null
        $repos = @('obra/superpowers','garrytan/gstack','safishamsi/graphify','cli/cli','vercel/vercel',
            'microsoft/playwright-mcp','openai/codex','openai/codex-plugin-cc','jarrodwatts/claude-hud',
            'nextlevelbuilder/ui-ux-pro-max-skill','pbakaus/impeccable','Leonxlnx/taste-skill',
            'emilkowalski/skills','heygen-com/hyperframes','remotion-dev/remotion','remotion-dev/skills',
            'perplexityai/modelcontextprotocol','firecrawl/firecrawl-mcp-server','apify/apify-mcp-server',
            'mvanhorn/last30days-skill','google-gemini/gemini-cli','blader/humanizer',
            'elevenlabs/elevenlabs-mcp','puppeteer/puppeteer','openai/whisper',
            'makenotion/notion-mcp-server','JuliusBrussee/caveman','vercel-labs/skills','ollama/ollama')
        foreach ($r in $repos) {
            $d = 'claude-42-repos\' + ($r -replace '/', '__')
            if (Test-Path $d) { Skip "clone $r" 'exists'; continue }
            Step "clone $r" 'git' @('clone', '-q', '--depth', '1', "https://github.com/$r.git", $d)
        }
    }

    # =========================================================================
    Section 'Summary'
    # =========================================================================
    Write-Host ("  done: {0}   skipped: {1}   failed: {2}" -f $S.Ok.Count, $S.Skip.Count, $S.Fail.Count)
    if ($S.Fail.Count)   { Write-Host ''; Write-Host 'Failed:' -ForegroundColor Red;     $S.Fail   | ForEach-Object { Write-Host "  - $_" } }
    if ($S.Skip.Count)   { Write-Host ''; Write-Host 'Skipped:' -ForegroundColor Yellow; $S.Skip   | ForEach-Object { Write-Host "  - $_" } }
    if ($S.Manual.Count) { Write-Host ''; Write-Host 'Finish by hand:';                  $S.Manual | ForEach-Object { Write-Host "  - $_" } }
    Write-Host ''
    Write-Host 'Next: open a NEW PowerShell window (so PATH updates apply), start "claude",'
    Write-Host 'run /mcp to sign in to Figma, Higgsfield, Apify, Metricool and Notion, and /plugin to see your plugins.'
}

Install-Claude42 -CliArgs $args
