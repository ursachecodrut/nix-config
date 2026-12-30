# Changing your own behavior

This machine is managed by Nix from `~/nix-config`. When the user asks you to change how you behave, edit these files. They are live, no rebuild needed:

| Change | Edit in `~/nix-config/modules/home-manager/programs/` | Takes effect |
|---|---|---|
| Standing instructions, for pi and opencode | `agents/AGENTS.md` (this file) | `/reload` in pi, new session in opencode |
| Skills, for pi and opencode | `agents/skills/<name>/SKILL.md` | `/reload` in pi, new session in opencode |
| pi extensions (commands, UI, tools, hooks) | `pi-coding-agent/extensions/*.ts` | `/reload` in pi |
| opencode plugins | `opencode/plugins/*.ts` | `opencode reload` |
| Status bar, for pi, opencode and Claude Code | `agents/status-bar.mjs` (run `node --test` after); values come from each tool's adapter | `/reload` in pi, restart opencode, live in Claude Code |
| MCP servers, for pi, opencode and Claude Code | `agents/mcp/personal.json` or `agents/mcp/work.json`, whichever `agents.profile` selects | `/reload` in pi; the others need the switch below |

- Settings, packages and third-party skills are declared in the `default.nix` files next to these. Edit those, then ask the user to run `home-manager switch --flake ~/nix-config`.
- Never edit files under `/nix/store`, or replace a symlink that points there.
- Do not commit unless the user asks. Show them the `git diff` instead.
