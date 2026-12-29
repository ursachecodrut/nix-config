// Claude Code adapter for the shared status bar in agents/status-bar.mjs
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { statusBar } from "../agents/status-bar.mjs";

// the terminal's own 16 colors, like the "dark-ansi" theme
const ANSI = { accent: 36, muted: 37, text: 39, dim: 90, success: 32, warning: 33, error: 31 };

const input = JSON.parse(readFileSync(0, "utf8"));
const cwd = input.workspace.current_dir;
const context = input.context_window;

const segments = statusBar(
	{
		cwd,
		branch: spawnSync("git", ["-C", cwd, "branch", "--show-current"], { encoding: "utf8" }).stdout?.trim(),
		model: input.model.id,
		level: input.effort?.level,
		cost: input.cost?.total_cost_usd,
		tokens: context && context.total_input_tokens + context.total_output_tokens,
		max: context?.context_window_size,
	},
	(Number(process.env.COLUMNS) || 80) - 4, // Claude Code pads the line
);
console.log(segments.map(([color, text]) => `\x1b[${ANSI[color]}m${text}`).join("") + "\x1b[0m");
