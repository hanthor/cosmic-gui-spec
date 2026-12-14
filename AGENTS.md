# For agents

This repository IS the instruction set. Start at **[SKILL.md](SKILL.md)** and follow
its routing table; read only the one or two files your task needs.

Working ON this repo: keep progressive disclosure. `SKILL.md` routes and never teaches;
each `skills/*/SKILL.md` teaches one thing, with YAML frontmatter (`name`, and a
`description` containing "Use when"). Catalog lives in `INDEX.md`. Do not duplicate
content across them. Do not hand-write counts: use
`<!-- count:NAME -->N<!-- /count -->` markers checked by `scripts/counts.sh --check`.
Every API/token claim must be verifiable at the commit in `reference/provenance.md`;
write "unverified" otherwise. Audits follow `audits/TEMPLATE.md` (40-char commit,
`path:line` citations, a "Not verified" section). Before committing run
`scripts/validate-spec.sh && tests/run-tests.sh && shellcheck scripts/*.sh tests/*.sh`.
