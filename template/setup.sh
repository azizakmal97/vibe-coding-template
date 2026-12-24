#!/usr/bin/env bash
# VibeCoding Template Setup Script — Mac / Linux / Git Bash on Windows
# Usage: bash /path/to/template/setup.sh [preset] (run from your NEW project folder)
#   preset: web | mobile | desktop | fullstack (asks interactively if omitted)

set -euo pipefail

PRESET="${1:-}"

# Check Node.js — hooks + scripts require it.
if ! command -v node &>/dev/null; then
  echo ""
  echo "ERROR: Node.js not found."
  echo "  All safety hooks (.claude/hooks/*.js) and setup scripts require Node.js."
  echo "  Without it: database protection, secret scanning, file-size budgets, command blocking are DISABLED."
  echo "  Install: https://nodejs.org or via nvm"
  echo ""
  read -p "Continue anyway? (y/N): " confirm
  [[ "$confirm" == "y" ]] || exit 1
else
  echo "Node.js: $(node --version)"
fi

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(pwd)"

echo ""
echo "VibeCoding Template Setup"
echo "========================="
echo "Project:  $PROJECT_DIR"
echo "Template: $TEMPLATE_DIR"
echo ""

# Guard: don't run inside the template folder
if [ "$PROJECT_DIR" = "$TEMPLATE_DIR" ]; then
  echo "ERROR: Run this from your project folder, not the template folder."
  echo "       cd /path/to/your-project && bash $TEMPLATE_DIR/setup.sh"
  exit 1
fi

# Create directory structure (includes new dirs: scripts, presets, .github/workflows, docs, skills/caveman-default)
echo "Creating directories..."
mkdir -p \
  .claude/agents \
  .claude/commands \
  .claude/hooks \
  .claude/rules \
  .claude/skills/design-system \
  .claude/skills/caveman-default \
  .claude/skills/security-audit \
  .claude/skills/verify \
  .claude/output-styles \
  .zcode/hooks \
  .zcode/.zcode-plugin \
  .cursor/rules \
  .github/workflows \
  scripts \
  docs \
  memory
echo "  + .claude/{agents,commands,hooks,rules,skills/*}"
echo "  + .zcode/{hooks,.zcode-plugin}"
echo "  + .github/workflows, scripts, docs, memory"

# Files to copy (universal, non-preset)
declare -A FILES=(
  # root docs
  ["AGENTS.md"]="AGENTS.md"
  [".cursorrules"]=".cursorrules"
  [".cursor/rules/project.mdc"]=".cursor/rules/project.mdc"
  [".windsurfrules"]=".windsurfrules"
  [".github/copilot-instructions.md"]=".github/copilot-instructions.md"
  # security gate config
  [".audit-accepted.json"]=".audit-accepted.json"
  [".semgrepignore"]=".semgrepignore"
  [".gitleaks.toml"]=".gitleaks.toml"
  ["PROGRESS.md"]="PROGRESS.md"
  # .claude root
  [".claude/settings.json"]=".claude/settings.json"
  [".claude/identity.json"]=".claude/identity.json"
  [".claude/package-manager.json"]=".claude/package-manager.json"
  # agents (existing 5 + new 2)
  [".claude/agents/code-reviewer.md"]=".claude/agents/code-reviewer.md"
  [".claude/agents/debugger.md"]=".claude/agents/debugger.md"
  [".claude/agents/test-writer.md"]=".claude/agents/test-writer.md"
  [".claude/agents/security-auditor.md"]=".claude/agents/security-auditor.md"
  [".claude/agents/refactorer.md"]=".claude/agents/refactorer.md"
  [".claude/agents/migration-writer.md"]=".claude/agents/migration-writer.md"
  [".claude/agents/graph-navigator.md"]=".claude/agents/graph-navigator.md"
  # commands (existing 3 + new 3 + aux 3)
  [".claude/commands/new-feature.md"]=".claude/commands/new-feature.md"
  [".claude/commands/fix-bug.md"]=".claude/commands/fix-bug.md"
  [".claude/commands/spec.md"]=".claude/commands/spec.md"
  [".claude/commands/done-check.md"]=".claude/commands/done-check.md"
  [".claude/commands/pr-review.md"]=".claude/commands/pr-review.md"
  [".claude/commands/resume.md"]=".claude/commands/resume.md"
  [".claude/commands/checkpoint.md"]=".claude/commands/checkpoint.md"
  [".claude/commands/graphify.md"]=".claude/commands/graphify.md"
  [".claude/commands/next-phase.md"]=".claude/commands/next-phase.md"
  [".claude/commands/autonomous.md"]=".claude/commands/autonomous.md"
  [".claude/commands/check-ci.md"]=".claude/commands/check-ci.md"
  [".claude/commands/audit.md"]=".claude/commands/audit.md"
  [".claude/commands/security-audit.md"]=".claude/commands/security-audit.md"
  [".claude/commands/handover.md"]=".claude/commands/handover.md"
  [".claude/commands/pre-publish.md"]=".claude/commands/pre-publish.md"
  [".claude/commands/forecast-storage.md"]=".claude/commands/forecast-storage.md"
  [".claude/commands/migrate.md"]=".claude/commands/migrate.md"
  [".claude/commands/deploy.md"]=".claude/commands/deploy.md"
  [".claude/commands/update-template.md"]=".claude/commands/update-template.md"
  [".claude/commands/close.md"]=".claude/commands/close.md"
  # hooks (existing 3 + new 3)
  [".claude/hooks/validate-command.js"]=".claude/hooks/validate-command.js"
  [".claude/hooks/post-edit-check.cjs"]=".claude/hooks/post-edit-check.cjs"
  [".claude/hooks/pre-db-migrate.cjs"]=".claude/hooks/pre-db-migrate.cjs"
  [".claude/hooks/session-start-resume.js"]=".claude/hooks/session-start-resume.js"
  [".claude/hooks/pre-commit-checkpoint.js"]=".claude/hooks/pre-commit-checkpoint.js"
  [".claude/hooks/check-file-size.js"]=".claude/hooks/check-file-size.js"
  [".claude/hooks/post-commit-push.js"]=".claude/hooks/post-commit-push.js"
  [".claude/hooks/config-protection.cjs"]=".claude/hooks/config-protection.cjs"
  [".claude/hooks/post-commit-update-progress.js"]=".claude/hooks/post-commit-update-progress.js"
  [".claude/hooks/post-commit-graphify.js"]=".claude/hooks/post-commit-graphify.js"
  [".claude/hooks/user-prompt-owner-rule.js"]=".claude/hooks/user-prompt-owner-rule.js"
  [".claude/hooks/stop-done-check.js"]=".claude/hooks/stop-done-check.js"
  [".claude/hooks/package.json"]=".claude/hooks/package.json"
  [".claude/hooks/post-edit-antislop.cjs"]=".claude/hooks/post-edit-antislop.cjs"
  [".claude/hooks/pre-artifact-antislop.cjs"]=".claude/hooks/pre-artifact-antislop.cjs"
  # rules (existing 4 + new 3)
  [".claude/rules/frontend.md"]=".claude/rules/frontend.md"
  [".claude/rules/backend.md"]=".claude/rules/backend.md"
  [".claude/rules/database.md"]=".claude/rules/database.md"
  [".claude/rules/api.md"]=".claude/rules/api.md"
  [".claude/rules/services.md"]=".claude/rules/services.md"
  [".claude/rules/refactor.md"]=".claude/rules/refactor.md"
  [".claude/rules/testing.md"]=".claude/rules/testing.md"
  [".claude/rules/methodology.md"]=".claude/rules/methodology.md"
  [".claude/rules/legacy-files.md"]=".claude/rules/legacy-files.md"
  [".claude/rules/naming.md"]=".claude/rules/naming.md"
  [".claude/rules/token-budget.md"]=".claude/rules/token-budget.md"
  [".claude/rules/caveman.md"]=".claude/rules/caveman.md"
  [".claude/rules/command-guide.md"]=".claude/rules/command-guide.md"
  [".claude/rules/simplicity.md"]=".claude/rules/simplicity.md"
  [".claude/rules/memory.md"]=".claude/rules/memory.md"
  [".claude/rules/production-readiness.md"]=".claude/rules/production-readiness.md"
  ["memory/MEMORY.md"]="memory/MEMORY.md"
  # output styles
  [".claude/output-styles/owner-short.md"]=".claude/output-styles/owner-short.md"
  # skills
  [".claude/skills/design-system/SKILL.md"]=".claude/skills/design-system/SKILL.md"
  [".claude/skills/caveman-default/SKILL.md"]=".claude/skills/caveman-default/SKILL.md"
  [".claude/skills/security-audit/SKILL.md"]=".claude/skills/security-audit/SKILL.md"
  [".claude/skills/security-audit/CHECKLISTS.md"]=".claude/skills/security-audit/CHECKLISTS.md"
  [".claude/skills/security-audit/NOTICE.md"]=".claude/skills/security-audit/NOTICE.md"
  [".claude/skills/verify/SKILL.md"]=".claude/skills/verify/SKILL.md"
  # zcode — static half; commands/agents/skills/hooks.json are generated below
  [".zcode/README.md"]=".zcode/README.md"
  [".zcode/config.json"]=".zcode/config.json"
  [".zcode/marketplace.json"]=".zcode/marketplace.json"
  [".zcode/.zcode-plugin/plugin.json"]=".zcode/.zcode-plugin/plugin.json"
  [".zcode/hooks/zcode-hook.mjs"]=".zcode/hooks/zcode-hook.mjs"
  # scripts
  ["scripts/check-file-sizes.mjs"]="scripts/check-file-sizes.mjs"
  ["scripts/ensure-gitignore.mjs"]="scripts/ensure-gitignore.mjs"
  ["scripts/graphify-bootstrap.mjs"]="scripts/graphify-bootstrap.mjs"
  ["scripts/graphify-rebuild.py"]="scripts/graphify-rebuild.py"
  ["scripts/init-progress.mjs"]="scripts/init-progress.mjs"
  ["scripts/pick-preset.mjs"]="scripts/pick-preset.mjs"
  ["scripts/audit-gate.mjs"]="scripts/audit-gate.mjs"
  ["scripts/audit-gate-lib.mjs"]="scripts/audit-gate-lib.mjs"
  ["scripts/sync-agent-rules.mjs"]="scripts/sync-agent-rules.mjs"
  ["scripts/sync-zcode.mjs"]="scripts/sync-zcode.mjs"
  ["scripts/auto-checkpoint.sh"]="scripts/auto-checkpoint.sh"
  ["scripts/auto-checkpoint.ps1"]="scripts/auto-checkpoint.ps1"
  ["scripts/antislop-check.mjs"]="scripts/antislop-check.mjs"
  # audit + handover + docs templates
  ["AUDIT_AND_ROADMAP.template.md"]="AUDIT_AND_ROADMAP.template.md"
  ["docs/HANDOVER.template.md"]="docs/HANDOVER.template.md"
  ["docs/ARCHITECTURE_PLAIN.template.md"]="docs/ARCHITECTURE_PLAIN.template.md"
  ["docs/FINDINGS_AND_PLAN_PLAIN.template.md"]="docs/FINDINGS_AND_PLAN_PLAIN.template.md"
  ["docs/LEARN_FULLSTACK.template.md"]="docs/LEARN_FULLSTACK.template.md"
  ["docs/PRODUCTION_READINESS_PLAIN.template.md"]="docs/PRODUCTION_READINESS_PLAIN.template.md"
  ["docs/HEADLESS_JOBS.template.md"]="docs/HEADLESS_JOBS.template.md"
  ["docs/PRODUCT.template.md"]="docs/PRODUCT.template.md"
  ["docs/THREAT_MODEL.template.md"]="docs/THREAT_MODEL.template.md"
)

echo ""
echo "Copying universal template files..."
copied=0
for src in "${!FILES[@]}"; do
  dst="${FILES[$src]}"
  src_path="$TEMPLATE_DIR/$src"
  dst_path="$PROJECT_DIR/$dst"

  if [ -f "$src_path" ]; then
    if [ -f "$dst_path" ]; then
      echo "  ~ $dst (exists, skipping)"
    else
      cp "$src_path" "$dst_path"
      echo "  + $dst"
      ((copied++)) || true
    fi
  else
    echo "  ! Source not found: $src" >&2
  fi
done

# Run preset picker (interactive or via $1)
echo ""
echo "Picking project preset..."
node "$TEMPLATE_DIR/scripts/pick-preset.mjs" "$PRESET" || {
  echo "ERROR: preset picker failed" >&2
  exit 1
}

# Generate the ZCode layout from whatever .claude/ this project ended up with.
echo ""
echo "Generating .zcode/ from .claude/..."
node scripts/sync-zcode.mjs || echo "  ! sync-zcode failed — run 'node scripts/sync-zcode.mjs' by hand" >&2

# Initialize PROGRESS.md with first phase
echo ""
echo "Initialising PROGRESS.md..."
node "$TEMPLATE_DIR/scripts/init-progress.mjs" || true

# .gitignore before the graph bootstrap, so graphify-out/ is ignored before it exists.
echo ""
echo "Configuring .gitignore..."
# The required lines live in ensure-gitignore.mjs, shared with setup.ps1 and /update-template.
node "$TEMPLATE_DIR/scripts/ensure-gitignore.mjs" || echo "  ! .gitignore update failed — run 'node scripts/ensure-gitignore.mjs' by hand" >&2

# Try graphify bootstrap (idempotent, never blocks)
echo ""
echo "Checking codebase for graphify..."
node "$TEMPLATE_DIR/scripts/graphify-bootstrap.mjs" || true

# .env.example
if [ ! -f ".env.example" ]; then
  cat > .env.example << 'EOF'
# Copy this file to .env.local and fill in your values
# Never commit .env.local

DATABASE_URL=
NEXTAUTH_SECRET=
NEXTAUTH_URL=http://localhost:3000

# Add your keys below
EOF
  echo "  + .env.example created"
fi

# Summary
echo ""
echo "═══════════════════════════════"
echo "Setup complete! Copied $copied universal files + preset assets."
echo ""
echo "Next steps:"
echo "  1. Edit CLAUDE.md — fill in [BRACKETED] sections"
echo "  2. Edit .claude/skills/design-system/SKILL.md — your colors/fonts"
echo "  3. Read PROGRESS.md — understand the session-resume protocol"
echo "  4. Read AGENTS.md — single source of truth for all AI tools"
echo "  5. Using ZCode? Read .zcode/README.md — its hooks need a plugin install"
echo "  6. git init && git add -A && git commit -m 'chore: initialize project'"
echo ""
echo "Start coding:"
echo "  /new-feature [name] — [description]"
echo "  /fix-bug [error or description]"
echo "  /spec           — runs by itself before a new feature"
echo "  /done-check     — runs by itself before a feature is called finished"
echo "  /pr-review [branch or PR number]"
echo "  /resume          — restore session state from PROGRESS.md"
echo "  /checkpoint      — verify + commit current work"
echo "  /next-phase      — start next pending phase"
echo "  /autonomous      — loop work unattended (token-aware bail-out)"
echo "  /check-ci        — ingest CI failures as PROGRESS entries"
echo "  /graphify        — update codebase knowledge graph"
echo "  /audit           — generate AUDIT_AND_ROADMAP.md"
echo "  /security-audit  — verified security audit + fix phase"
echo "  /handover        — refresh plain-English docs/"
echo ""
