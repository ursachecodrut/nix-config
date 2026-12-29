/**
 * Footer: pi adapter for the shared status bar in agents/status-bar.mjs
 */
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { truncateToWidth } from "@earendil-works/pi-tui";
import { statusBar } from "../../agents/status-bar.mjs";

export default function (pi: ExtensionAPI) {
	pi.on("session_start", async (_event, ctx) => {
		ctx.ui.setFooter((tui, theme, footerData) => ({
			dispose: footerData.onBranchChange(() => tui.requestRender()),
			invalidate() {},
			render(width: number): string[] {
				const usage = ctx.getContextUsage();
				// replies, tool calls and compactions all carry their own usage
				const cost = ctx.sessionManager
					.getEntries()
					.reduce((sum, entry: any) => sum + ((entry.message ?? entry).usage?.cost?.total ?? 0), 0);
				const segments = statusBar(
					{
						cwd: ctx.cwd,
						branch: footerData.getGitBranch(),
						model: ctx.model?.id,
						level: ctx.model?.reasoning ? pi.getThinkingLevel() : "off",
						cost,
						tokens: usage?.tokens,
						max: usage?.contextWindow ?? ctx.model?.contextWindow,
					},
					width,
				);
				return [truncateToWidth(segments.map(([color, text]) => theme.fg(color, text)).join(""), width)];
			},
		}));
	});
}
