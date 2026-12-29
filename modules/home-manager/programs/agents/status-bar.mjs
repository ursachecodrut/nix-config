// Status bar shared by pi, opencode and Claude Code:
//   cwd │ branch           model (level) │ $0.42 │ ████░░░░░░░░ 53.0k/200.0k (27%)
// Each tool has a small adapter that collects the values and maps the color names to its theme:
//   pi-coding-agent/extensions/status-footer.ts, opencode/plugins/status-bar/tui.tsx, claude-code/statusline.mjs

const BAR_WIDTH = 12;

const fmt = (n) =>
	n >= 1_000_000 ? `${(n / 1_000_000).toFixed(1)}M` : n >= 1000 ? `${(n / 1000).toFixed(1)}k` : `${n}`;

/** Returns one line as [color, text] pairs. Colors: accent, muted, text, dim, success, warning, error. */
export function statusBar({ cwd, branch, model, level, cost, tokens, max }, width) {
	const home = process.env.HOME;
	const dir = home && (cwd === home || cwd.startsWith(`${home}/`)) ? `~${cwd.slice(home.length)}` : cwd;

	const pct = tokens != null && max > 0 ? Math.min(100, (tokens / max) * 100) : 0;
	const filled = Math.round((pct / 100) * BAR_WIDTH);
	const barColor = pct >= 90 ? "error" : pct >= 70 ? "warning" : "success";
	const usage = `${tokens != null ? fmt(tokens) : "?"}/${max ? fmt(max) : "?"}`;

	const sep = ["dim", " │ "];
	const left = [["accent", dir], ...(branch ? [sep, ["muted", branch]] : [])];
	const right = [
		["text", model || "no-model"],
		...(level ? [["dim", ` (${level})`]] : []),
		// list-price estimate: on a subscription this is not what you pay
		...(cost != null ? [sep, ["muted", `$${cost.toFixed(2)}`]] : []),
		sep,
		[barColor, "█".repeat(filled)],
		["dim", "░".repeat(BAR_WIDTH - filled)],
		["text", ` ${usage}${tokens != null ? ` (${pct.toFixed(0)}%)` : ""}`],
	];

	const length = [...left, ...right].reduce((n, [, text]) => n + text.length, 0);
	return [...left, ["text", " ".repeat(Math.max(1, width - length))], ...right];
}
