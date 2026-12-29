/**
 * Custom footer: cwd · git branch · model · thinking level · context bar (tokens / max)
 */
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const fmt = (n: number) =>
	n >= 1_000_000 ? `${(n / 1_000_000).toFixed(1)}M` : n >= 1000 ? `${(n / 1000).toFixed(1)}k` : `${n}`;

export default function (pi: ExtensionAPI) {
	pi.on("session_start", async (_event, ctx) => {
		ctx.ui.setFooter((tui, theme, footerData) => {
			const unsub = footerData.onBranchChange(() => tui.requestRender());
			return {
				dispose: unsub,
				invalidate() {},
				render(width: number): string[] {
					let cwd = ctx.cwd;
					const home = process.env.HOME;
					if (home && cwd.startsWith(home)) cwd = "~" + cwd.slice(home.length);

					const branch = footerData.getGitBranch();
					const model = ctx.model?.id ?? "no-model";
					const level = ctx.model?.reasoning ? pi.getThinkingLevel() : "off";

					const usage = ctx.getContextUsage();
					const max = usage?.contextWindow ?? ctx.model?.contextWindow ?? 0;
					const tokens = usage?.tokens ?? null;
					const pct = tokens != null && max > 0 ? Math.min(100, (tokens / max) * 100) : 0;
					const barW = 12;
					const filled = Math.round((pct / 100) * barW);
					const color = pct >= 90 ? "error" : pct >= 70 ? "warning" : "success";
					const bar =
						theme.fg(color, "█".repeat(filled)) + theme.fg("dim", "░".repeat(barW - filled));
					const ctxStr = `${bar} ${tokens != null ? fmt(tokens) : "?"}/${max ? fmt(max) : "?"}` +
						(tokens != null ? ` (${pct.toFixed(0)}%)` : "");

					const sep = theme.fg("dim", " │ ");
					const left = [
						theme.fg("accent", cwd),
						branch ? theme.fg("muted", ` ${branch}`) : "",
					].filter(Boolean).join(sep);
					const right = [
						theme.fg("text", model) + theme.fg("dim", ` (${level})`),
						ctxStr,
					].join(sep);

					const pad = " ".repeat(Math.max(1, width - visibleWidth(left) - visibleWidth(right)));
					return [truncateToWidth(left + pad + right, width)];
				},
			};
		});
	});
}
