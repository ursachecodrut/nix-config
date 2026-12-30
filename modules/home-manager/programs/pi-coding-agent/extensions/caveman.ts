// Always-on caveman mode for pi: mirrors the Claude plugin's SessionStart hook.
// Injects the caveman SKILL.md ruleset into the system prompt every turn.
// /caveman [lite|full|ultra|wenyan-lite|wenyan-full|wenyan-ultra|off]
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const SKILL = join(homedir(), ".pi/agent/git/github.com/JuliusBrussee/caveman/skills/caveman/SKILL.md");
const MODES = ["lite", "full", "ultra", "wenyan-lite", "wenyan-full", "wenyan-ultra", "off"];

export default function (pi: ExtensionAPI) {
	let mode = process.env.CAVEMAN_MODE || "off";
	let rules = "";
	try {
		rules = readFileSync(SKILL, "utf8").replace(/^---[\s\S]*?\n---\n/, "").trim();
	} catch {
		// package missing: stay inert
	}

	const status = (ctx: any) => ctx?.ui?.setStatus?.("caveman", mode === "off" ? undefined : `caveman:${mode}`);

	pi.registerCommand("caveman", {
		description: "Caveman mode: lite|full|ultra|wenyan-*|off",
		getArgumentCompletions: (prefix: string) =>
			MODES.filter((m) => m.startsWith(prefix)).map((m) => ({ value: m, label: m })),
		handler: async (args, ctx) => {
			const next = (args || "").trim() || "full";
			if (!MODES.includes(next)) return ctx.ui.notify(`Unknown caveman mode: ${next}`, "warning");
			mode = next;
			status(ctx);
			ctx.ui.notify(`Caveman: ${mode}`, "info");
		},
	});

	pi.on("input", async (event) => {
		if (/\b(stop caveman|normal mode)\b/i.test(String(event?.text || ""))) mode = "off";
	});

	pi.on("session_start", async (_e, ctx) => status(ctx));

	pi.on("before_agent_start", async (event: any) => {
		const sections = event?.systemPromptOptions?.sections;
		if (!rules || mode === "off") {
			if (sections) delete sections.caveman;
			return;
		}
		const text = `${rules}\n\nCurrent caveman level: ${mode}.`;
		if (sections && typeof sections === "object") {
			sections.caveman = text;
			return;
		}
		return { systemPrompt: `${event.systemPrompt ?? ""}\n\n${text}` };
	});
}
