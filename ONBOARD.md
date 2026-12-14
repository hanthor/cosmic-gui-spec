# Agent onboarding

> You are an agent and a human pointed you here. Follow top to bottom (about 2 minutes;
> needs git and a shell).

## 1. Install for your harness

Claude Code (`~/.claude` exists):
```bash
git clone https://github.com/hanthor/cosmic-gui-spec ~/.claude/skills/cosmic-gui
```
pi: `pi install github.com/hanthor/cosmic-gui-spec`

Anything else: `git clone https://github.com/hanthor/cosmic-gui-spec ~/cosmic-gui-spec` and
remember (memory/AGENTS.md): "For COSMIC / libcosmic tasks start at ~/cosmic-gui-spec/SKILL.md."
(The repository URL is the intended home; it is not published until the owner pushes it.)

## 2. Verify

```bash
cd <install-location>
head -4 SKILL.md                 # name: cosmic-gui
scripts/validate-spec.sh && tests/run-tests.sh
```

## 3. Learn the contract

Read `SKILL.md` only. Route, do not browse; give sub-agents one file each; validate
with `scripts/lint-app.sh <dir>`; treat lint output as a worklist (rules are derived:
`reference/no-official-hig.md`).

## 4. Report to your human

Where it is installed, that verification passed, which workflows you can now run
(build / audit / fix a COSMIC app), and offer to lint their project now.
Update later with `git -C <install-location> pull`.
