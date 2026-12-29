# Inventory

Names only. No client urls and no tokens.

## Cursor

User skills live in `~/.cursor/skills`. User agents live in `~/.cursor/agents`. The pstack plugin is installed from the Cursor marketplace, version `0.15.46`. `cursor-team-kit` `1.2.0` is in the local plugins folder.

MCP already configured: Figma, Figma Desktop, Atlassian, codegraph, context7, engram, stitch, agent-browser.

## OpenCode

Oh My OpenAgent is configured. Agents present include Sisyphus, Hephaestus, Prometheus, Atlas, and Gentleman, plus the shared engineering agents. This repo adds `zigl`, `zninja`, `zsensei` and `zsecurity` by symlink. It does not remove the others.

MCP already configured: Atlassian, codegraph, context7, engram, Figma Desktop, stitch, agent-browser. Figma cloud is not in this OpenCode config.

## Repo skills

`scripts/link.sh` points the skills in `skills/` at Cursor and OpenCode. `ts-effect-codebase` is the TypeScript/Effect baseline and the review bar `zsensei` uses on those repos. `design-principles` and `project-goals` read and write the target repo files docs/design-principles.md and docs/project-goals.md. This home does not copy those files.

## Shared skills folder

`~/.agents/skills` is read by more than one tool. Matt Pocock's skills were installed there and mirrored into Cursor and OpenCode when the name was free. See `docs/value-review.md` for the `tdd` name collision.
