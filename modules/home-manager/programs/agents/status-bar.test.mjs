// run with: node --test
import assert from "node:assert/strict";
import test from "node:test";
import { statusBar } from "./status-bar.mjs";

process.env.HOME = "/home/me";
const values = { cwd: "/home/me/repo", branch: "main", model: "m", level: "high", tokens: 50_000, max: 200_000 };
const line = (v, width = 80) => statusBar({ ...values, ...v }, width).map(([, text]) => text).join("");
const barColor = (tokens) => statusBar({ ...values, tokens }, 80).find(([, text]) => text.startsWith("█"))[0];

test("fills the width", () => {
	assert.equal(line({}).length, 80);
	assert.match(line({}), /^~\/repo │ main +m \(high\) │ ███░░░░░░░░░ 50\.0k\/200\.0k \(25%\)$/);
});
test("session cost", () => {
	assert.match(line({ cost: 1.239 }), /m \(high\) │ \$1\.24 │ ███/);
	assert.match(line({ cost: 0 }), /│ \$0\.00 │/);
});
test("missing values", () => {
	assert.match(line({ branch: null, model: null, level: null, tokens: null, max: 0 }), /^~\/repo +no-model │ ░{12} \?\/\?$/);
});
test("only shortens the real home directory", () => {
	assert.match(line({ cwd: "/home/me2/x" }), /^\/home\/me2\/x /);
});
test("bar color follows usage, and overflow is capped", () => {
	assert.deepEqual([100_000, 140_000, 180_000].map(barColor), ["success", "warning", "error"]);
	assert.match(line({ tokens: 300_000 }), /█{12} 300\.0k\/200\.0k \(100%\)$/);
});
