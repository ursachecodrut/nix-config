/**
 * /clear: start a fresh session (same as built-in /new). Old session stays on disk for /resume.
 */
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	pi.registerCommand("clear", {
		description: "Clear the conversation (start a fresh session)",
		handler: async (_args, ctx) => {
			await ctx.waitForIdle();
			await ctx.newSession();
		},
	});
}
