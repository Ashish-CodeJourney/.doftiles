# dotfiles — Ashish Vaghela

Personal dotfiles for Linux (Ubuntu/Debian). Symlink-based. Idempotent install script.

Covers: shell, git, Java, Node, AI coding tools (Claude Code + OpenCode), all agents and skills.

---

## Quick Install (new machine)

```bash
# 1. Clone
git clone git@github.com:Ashish-CodeJourney/.doftiles.git ~/.dotfiles
# or via HTTPS:
git clone https://github.com/Ashish-CodeJourney/.doftiles.git ~/.dotfiles

# 2. Run installer
cd ~/.dotfiles && bash install.sh
```

That's it. The script installs all tools, symlinks all config files, and sets up Claude/OpenCode.

---

## What's Inside

```
~/.dotfiles/
├── install.sh              # Main bootstrap script
├── zsh/
│   ├── .zshrc              # Zsh config (Oh My Zsh + Powerlevel10k + plugins)
│   └── .p10k.zsh           # Powerlevel10k theme config (rainbow, nerdfont-v3)
├── git/
│   └── .gitconfig          # Git config (GPG signing, rebase pull, autocrlf)
├── profile/
│   └── .profile            # Login shell env (PATH, JetBrains Toolbox)
├── claude/
│   ├── CLAUDE.md           # Core AI principles (TDD, TS strict, functional)
│   ├── settings.json       # Claude Code settings (plugins, hooks, theme)
│   ├── agents/             # 10 Claude Code / OpenCode agents
│   └── commands/           # 5 slash commands
├── skills/                 # Custom skills persisted across machines
└── opencode/
    └── opencode.json       # OpenCode config (points at CLAUDE.md + skills)
```

---

## Tools Installed

| Tool | Version | Purpose |
|------|---------|---------|
| Zsh | system | Shell |
| Oh My Zsh | latest | Zsh framework |
| Powerlevel10k | latest | Prompt theme |
| zsh-autosuggestions | latest | Fish-like suggestions |
| MesloLGS NF | latest | Nerd Font for Powerlevel10k |
| NVM | v0.40.3 | Node version manager |
| Node.js | 25.9.0 | JavaScript runtime |
| pnpm | latest | Fast package manager |
| SDKMAN | latest | JVM version manager |
| Java | 21.0.4-tem | Eclipse Temurin JDK 21 LTS |
| lsd | 1.1.5 | Modern `ls` with icons |
| Claude Code | latest | AI coding CLI (Anthropic) |
| OpenCode | latest | AI coding TUI |

---

## Shell Setup

### .zshrc highlights

- **Theme:** `powerlevel10k/powerlevel10k`
- **Plugins:** `git`, `zsh-autosuggestions`
- **NVM:** loaded for Node version management
- **SDKMAN:** loaded for Java/JVM management
- **pnpm:** PATH configured
- **OpenCode:** `~/.opencode/bin` on PATH
- **Aliases:** `ls` → `lsd` (icons), `python` → `python3`
- **SSH agent:** persists across sessions, asks passphrase once per day

### Powerlevel10k config

`.p10k.zsh` was generated with:
- nerdfont-v3 + powerline style
- Rainbow colors
- 2-line prompt, angled separators, right frame
- Transient prompt, instant prompt
- 12h time display

To regenerate: `p10k configure`

> **IMPORTANT for new machine:** Set terminal font to **MesloLGS NF** before starting Zsh, or the prompt will have broken characters.
>
> - **Konsole:** Settings → Edit Current Profile → Appearance → Font → MesloLGS NF
> - **GNOME Terminal:** Preferences → Profile → Text → Custom font → MesloLGS NF
> - **Alacritty:** `font.normal.family: MesloLGS NF` in `alacritty.yml`

---

## Git Config

```
~/.gitconfig (symlinked from git/.gitconfig)
```

Key settings:
- **GPG commit signing** — `commit.gpgsign = true`
- **GPG tag signing** — `tag.gpgSign = true`
- **Signing key** — `60B79BD2509A0DEE`
- **Pull strategy** — rebase (`pull.rebase = true`)
- **Autostash on rebase** — `rebase.autostash = true`
- **Line endings** — `core.autocrlf = input` (Linux-safe)
- **Author** — Ashish Vaghela / ashish.vaghela@nelkinda.com

### GPG on a new machine

```bash
# Export from old machine
gpg --export-secret-keys 60B79BD2509A0DEE | gpg --armor > private-key.asc
# Import on new machine
gpg --import private-key.asc
gpg --edit-key 60B79BD2509A0DEE  → trust → 5 → y → quit
```

---

## Node (NVM)

```bash
# NVM is loaded by .zshrc automatically.
# Default version:
node --version   # v25.9.0

# Switch versions:
nvm install 22
nvm use 22
nvm alias default 22

# List installed:
nvm ls
```

Pinned version: **v25.9.0**

---

## Java (SDKMAN)

```bash
# SDKMAN is loaded by .zshrc automatically.
java -version    # openjdk 21.0.4 (Eclipse Temurin)

# Install a different version:
sdk install java 21.0.4-tem
sdk install java 17.0.11-tem

# Switch versions:
sdk use java 17.0.11-tem
sdk default java 21.0.4-tem

# List available:
sdk list java
```

Pinned version: **21.0.4-tem** (Eclipse Temurin LTS)

---

## AI Tools

### Claude Code

Claude Code is Anthropic's CLI for AI-assisted development.

```bash
claude --version         # 2.1.131
claude                   # Start interactive session
claude "explain this"    # One-shot query
```

**Config at:** `~/.claude/` (symlinked from `dotfiles/claude/`)

#### Plugins installed

| Plugin | Purpose |
|--------|---------|
| `caveman@caveman` | Ultra-compressed communication mode |
| `frontend-design@claude-plugins-official` | High-quality frontend design generation |

Install plugins on new machine:
```bash
claude plugin install caveman@caveman
claude plugin install frontend-design@claude-plugins-official
```

#### PostToolUse hook

After every Write/Edit on `.ts` or `.tsx` files, Claude automatically runs:
1. `npx prettier --write` — format
2. `npx eslint --fix` — fix lint

Requires `prettier` and `eslint` in the project's `node_modules`. Fails silently if not present.

---

### OpenCode

OpenCode is a TUI AI coding tool that reads the same CLAUDE.md, agents, and skills as Claude Code.

```bash
opencode              # Launch TUI
opencode --version    # 1.14.39
```

**Config at:** `~/.config/opencode/opencode.json` (symlinked from `dotfiles/opencode/opencode.json`)

OpenCode reads:
- `~/.claude/CLAUDE.md` — core principles
- `~/.claude/skills/*/SKILL.md` — all 32 skills
- `~/.claude/agents/*.md` — all 10 agents

---

### Agents

Agents are autonomous subprocesses for complex multi-step work. Installed at `~/.claude/agents/` and `~/.config/opencode/agent/`.

| Agent | Purpose |
|-------|---------|
| `tdd-guardian` | TDD coach: RED→GREEN→MUTATE→KILL MUTANTS→REFACTOR cycle |
| `ts-enforcer` | TypeScript strict mode: no `any`, schema-first, immutability |
| `refactor-scan` | Post-green refactoring analysis: semantic vs structural duplication |
| `docs-guardian` | World-class docs creation and improvement (7 pillars) |
| `adr` | Architecture Decision Records for significant choices |
| `learn` | Captures institutional knowledge into CLAUDE.md |
| `pr-reviewer` | PR review against TDD/TS/functional standards, posts to GitHub |
| `use-case-data-patterns` | Maps features through system to data access patterns |
| `progress-guardian` | Feature progress tracking via `plans/` directory |
| `twelve-factor-audit` | Audits Node.js services against 12-Factor App methodology |

---

### Slash Commands

Invoke in Claude Code: `/command-name` or OpenCode: `/command-name`

| Command | Purpose |
|---------|---------|
| `/setup` | Onboard new project: detects stack, generates CLAUDE.md + hooks + PR agent |
| `/plan` | Create plan doc in `plans/` on feature branch — no code written |
| `/pr` | Pre-flight quality gate (mutation test + refactor + lint) then creates PR |
| `/continue` | Resume after PR merge: pull main, update plan, create branch |
| `/generate-pr-review` | Generate project-specific PR reviewer from codebase conventions |

---

### Skills

39 skills installed from curated sources and persisted custom sources. Live at `~/.claude/skills/` (symlinks to `~/.agents/skills/`).

Load in Claude Code: `Load the tdd skill.` or `Use the typescript-strict skill.`

#### TDD & Testing
| Skill | Purpose |
|-------|---------|
| `tdd` | Full TDD workflow with examples |
| `testing` | Behavior-focused testing, factory functions, public API only |
| `mutation-testing` | Run/interpret mutation testing, kill survivors |
| `test-design-reviewer` | Review test quality: naming, coverage gaps, assertion strength |
| `front-end-testing` | UI testing with Testing Library + Vitest browser mode |
| `react-testing` | React component/hook behavior testing |

#### TypeScript
| Skill | Purpose |
|-------|---------|
| `typescript-strict` | Strict mode: `unknown` over `any`, schema-first, readonly, options objects |
| `api-design` | REST/GraphQL API design, schema-first contracts |

#### Architecture
| Skill | Purpose |
|-------|---------|
| `hexagonal-architecture` | Ports & adapters, domain/application/infrastructure layers |
| `domain-driven-design` | Bounded contexts, aggregates, value objects, ubiquitous language |
| `twelve-factor` | 12-Factor App patterns for Node.js/TS |
| `finding-seams` | Make untestable code testable via seam identification |
| `characterisation-tests` | Document existing behavior before changes |

#### Code Quality
| Skill | Purpose |
|-------|---------|
| `functional` | Immutability, pure functions, composition, no mutation |
| `refactoring` | When/how to refactor: semantic vs structural duplication |
| `expectations` | Write CLAUDE.md guidelines with WHY + examples |
| `planning` | Feature plan structure: AC format, TDD step sizing |

#### Debugging & DevOps
| Skill | Purpose |
|-------|---------|
| `ci-debugging` | Diagnose CI failures, reproduce locally, fix flaky tests |
| `cli-design` | stdout/stderr separation, exit codes, composability |

#### Learning & Discovery
| Skill | Purpose |
|-------|---------|
| `teach-me` | Interactive tutoring: `/teach-me <topic>` |
| `find-skills` | Discover skills from the open ecosystem via `npx skills` |
| `find-gaps` | Adversarial review: interrogates plans/AC one question at a time |
| `grill-me` | Pre-implementation plan interrogation with recommended answers |

#### Visualization
| Skill | Purpose |
|-------|---------|
| `diagrams` | Mermaid diagrams: sequence, architecture, ERD, flowcharts |
| `storyboard` | Multi-surface design audits before code |

#### Web Quality (addyosmani/web-quality-skills)
| Skill | Purpose |
|-------|---------|
| `accessibility` | WCAG, ARIA, keyboard nav, screen reader testing |
| `performance` | Core Web Vitals, bundle size, lazy loading |
| `core-web-vitals` | LCP, INP, CLS measurement and improvement |
| `seo` | Semantic HTML, structured data, crawlability |
| `best-practices` | Security headers, HTTPS, deprecations |
| `web-quality-audit` | Full web quality sweep |

#### Design (pbakaus/impeccable)
| Skill | Purpose |
|-------|---------|
| `impeccable` | Frontend design vocabulary + 17 steering commands: `/shape /critique /audit /polish /typeset /colorize /animate /layout /harden /clarify /adapt /bolder /quieter /distill /delight /optimize /overdrive` |

#### Interview (mattpocock/skills)
| Skill | Purpose |
|-------|---------|
| `grill-me` | Relentless plan/design interrogation before building |

#### Java & Spring (sivaprasadreddy/sivalabs-agent-skills)
| Skill | Purpose |
|-------|---------|
| `apply-renovate-prs` | Apply open Renovate PR changes locally for combined verification |
| `java-code-review` | Review Java changes for correctness, maintainability, and test gaps |
| `jspecify` | Add and configure JSpecify nullability checking |
| `pair-programming` | Collaborate through small, explicitly reviewed implementation steps |
| `progen` | Scaffold Spring Boot projects with the ProGen CLI |
| `spring-boot` | Build and test Spring Boot applications using recommended practices |
| `spring-modulith-verifier` | Verify Spring Modulith package structure and boundaries |

---

### Managing Skills

```bash
# List all installed skills
npx skills list -g

# Update to latest
npx skills update -g

# Add skills for more agents (Codex, Cursor, Copilot...)
bash install.sh --skip-tools --skip-links   # re-runs AI setup only

# Or manually:
curl -fsSL https://raw.githubusercontent.com/citypaul/.dotfiles/main/install-claude.sh | bash
```

---

## Install Options

```bash
# Full install (first-time)
bash install.sh

# Re-link dotfiles only (after pulling updates)
bash install.sh --skip-tools --skip-ai

# Tools only, no links or AI
bash install.sh --skip-links --skip-ai

# AI tools only
bash install.sh --skip-tools --skip-links
```

---

## Updating Dotfiles

```bash
cd ~/.dotfiles
git pull
# Re-link if files were added/removed:
bash install.sh --skip-tools --skip-ai
```

---

## Manual Steps (not automated)

These require interactive auth or hardware and can't be scripted:

1. **SSH key** — generate and add to GitHub/GitLab:
   ```bash
   ssh-keygen -t ed25519 -C "ashish.vaghela@nelkinda.com"
   cat ~/.ssh/id_ed25519.pub   # paste to GitHub → Settings → SSH keys
   ```

2. **GPG key** — import from backup (see Git Config section above)

3. **Terminal font** — set to `MesloLGS NF` in terminal preferences

4. **Claude Code auth** — `claude auth login` (browser OAuth)

5. **OpenCode auth** — `opencode` → follow provider setup prompts

6. **JetBrains Toolbox** — install manually from https://www.jetbrains.com/toolbox-app/

---

## Troubleshooting

**Prompt looks broken (boxes/question marks):**
→ Terminal font is not set to MesloLGS NF. See terminal font instructions above.

**`sdk` command not found:**
→ SDKMAN needs zsh. Open a new zsh session after install. `source ~/.sdkman/bin/sdkman-init.sh`

**`nvm` command not found:**
→ Open a new terminal, or: `source ~/.nvm/nvm.sh`

**Claude settings.json loses statusline after fresh install:**
→ Install the caveman plugin first (`claude plugin install caveman@caveman`). It regenerates the statusline command automatically.

**GPG signing fails on commits:**
→ `export GPG_TTY=$(tty)` is in `.zshrc`. If still failing: `gpgconf --kill gpg-agent && gpg-agent --daemon`

**lsd icons not showing:**
→ Terminal font must be a Nerd Font. MesloLGS NF is installed by the script.

---

## Sources & Credits

| Source | What |
|--------|------|
| [citypaul/.dotfiles](https://github.com/citypaul/.dotfiles) | Claude/OpenCode framework: CLAUDE.md, agents, commands, skills |
| [addyosmani/web-quality-skills](https://github.com/addyosmani/web-quality-skills) | Web quality skills (MIT) |
| [pbakaus/impeccable](https://impeccable.style/skills/) | Design skills (Apache 2.0) |
| [mattpocock/skills](https://skills.sh/mattpocock/skills/grill-me) | grill-me skill |
| [sivaprasadreddy/sivalabs-agent-skills](https://github.com/sivaprasadreddy/sivalabs-agent-skills) | Java and Spring development skills |
| [skills.sh](https://skills.sh) | Skills package manager |
| [romkatv/powerlevel10k](https://github.com/romkatv/powerlevel10k) | Zsh prompt theme |
| [ohmyzsh/ohmyzsh](https://github.com/ohmyzsh/ohmyzsh) | Zsh framework |
| [nvm-sh/nvm](https://github.com/nvm-sh/nvm) | Node version manager |
| [sdkman/sdkman-cli](https://sdkman.io) | JVM version manager |
| [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd) | ADHD productivity tool |
