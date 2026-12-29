/**
 * Vim mode for the input editor.
 *
 * Modes: INSERT (default) / NORMAL.  Esc: insert -> normal.  In normal mode Esc
 * clears a pending command, otherwise falls through to pi (abort agent).
 * Enter, Ctrl-keys, arrows, paste etc. always pass through to pi.
 *
 * Normal mode:
 *   motions   h l j k w b e 0 ^ $ gg G f{c} F{c} t{c} T{c}   (counts: 3w, 2j …)
 *   insert    i a I A o O
 *   edit      x X D C s S r{c} p P u
 *   operators d c y  + motion / dd cc yy / iw aw   (e.g. d2w, cw, y$, dfx, ciw)
 *   Y = yy.  Word motions are line-local.  Register is internal (unnamed only).
 */
import { CustomEditor, type ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { matchesKey, truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const K = {
	left: "\x1b[D",
	right: "\x1b[C",
	up: "\x1b[A",
	down: "\x1b[B",
	home: "\x01",
	end: "\x05",
	bs: "\x7f",
	undo: "\x1f",
};

const seg = new Intl.Segmenter(undefined, { granularity: "grapheme" });
const glen = (s: string) => {
	let n = 0;
	for (const _ of seg.segment(s)) n++;
	return n;
};
const cls = (ch: string | undefined) => (ch === undefined || /\s/.test(ch) ? 0 : /\w/.test(ch) ? 1 : 2);

function wordFwd(s: string, c: number, n: number): number {
	for (let i = 0; i < n; i++) {
		if (c >= s.length) break;
		const k = cls(s[c]);
		if (k !== 0) while (c < s.length && cls(s[c]) === k) c++;
		while (c < s.length && cls(s[c]) === 0) c++;
	}
	return c;
}
function wordBack(s: string, c: number, n: number): number {
	for (let i = 0; i < n; i++) {
		if (c <= 0) break;
		c--;
		while (c > 0 && cls(s[c]) === 0) c--;
		const k = cls(s[c]);
		while (c > 0 && cls(s[c - 1]) === k) c--;
	}
	return c;
}
function runEnd(s: string, c: number): number {
	const k = cls(s[c]);
	while (c + 1 < s.length && cls(s[c + 1]) === k) c++;
	return c;
}
function wordEnd(s: string, c: number, n: number): number {
	for (let i = 0; i < n; i++) {
		if (c + 1 >= s.length) break;
		c++;
		while (c < s.length - 1 && cls(s[c]) === 0) c++;
		c = runEnd(s, c);
	}
	return c;
}

type Range = { a: number; b: number }; // offsets in whole text, [a,b)
type Reg = { text: string; linewise: boolean };

class VimEditor extends CustomEditor {
	private mode: "normal" | "insert" = "insert";
	private buf = "";
	private reg: Reg = { text: "", linewise: false };

	// ---- low level helpers -------------------------------------------------
	private raw(data: string) {
		super.handleInput(data);
	}
	private lines() {
		return this.getLines();
	}
	private off(line: number, col: number) {
		const ls = this.lines();
		let o = 0;
		for (let i = 0; i < line; i++) o += ls[i]!.length + 1;
		return o + col;
	}
	private pos(o: number) {
		const ls = this.lines();
		for (let i = 0; i < ls.length; i++) {
			if (o <= ls[i]!.length) return { line: i, col: o };
			o -= ls[i]!.length + 1;
		}
		const l = ls.length - 1;
		return { line: l, col: ls[l]!.length };
	}
	private moveTo(line: number, col: number) {
		let g = 0;
		while (this.getCursor().line > line && g++ < 1000) this.raw(K.up);
		while (this.getCursor().line < line && g++ < 1000) this.raw(K.down);
		this.raw(K.home);
		g = 0;
		while (this.getCursor().col > 0 && g++ < 1000) this.raw(K.left);
		const n = glen(this.lines()[line]!.slice(0, col));
		for (let i = 0; i < n; i++) this.raw(K.right);
	}
	private moveOff(o: number) {
		const p = this.pos(o);
		this.moveTo(p.line, p.col);
	}
	private slice(r: Range) {
		return this.getText().slice(r.a, r.b);
	}
	private deleteRange(r: Range) {
		if (r.b <= r.a) return;
		const text = this.getText();
		const expected = text.slice(0, r.a) + text.slice(r.b);
		this.moveOff(r.b);
		const n = glen(text.slice(r.a, r.b));
		for (let i = 0; i < n; i++) this.raw(K.bs);
		if (this.getText() !== expected) {
			this.setText(expected);
			this.moveOff(r.a);
		}
	}
	private insertAt(text: string) {
		this.insertTextAtCursor(text);
	}
	private clamp() {
		const { line, col } = this.getCursor();
		const len = this.lines()[line]!.length;
		if (len > 0 && col >= len) this.raw(K.left);
	}
	private setMode(m: "normal" | "insert") {
		if (m === "normal" && this.mode === "insert" && this.getCursor().col > 0) this.raw(K.left);
		this.mode = m;
		this.buf = "";
		this.tui.requestRender();
	}
	private lineRange(l1: number, l2: number): Range {
		const ls = this.lines();
		const last = ls.length - 1;
		const a = this.off(l1, 0);
		const end = this.off(l2, ls[l2]!.length);
		if (l2 < last) return { a, b: end + 1 };
		if (l1 > 0) return { a: a - 1, b: end };
		return { a, b: end };
	}

	// ---- input -------------------------------------------------------------
	handleInput(data: string): void {
		if (matchesKey(data, "escape")) {
			if (this.mode === "insert") this.setMode("normal");
			else if (this.buf) {
				this.buf = "";
				this.tui.requestRender();
			} else super.handleInput(data);
			return;
		}
		if (this.mode === "insert") return super.handleInput(data);

		const printable = [...data].length === 1 && data.charCodeAt(0) >= 32 && data !== "\x7f";
		if (!printable) return super.handleInput(data);

		this.buf += data;
		const res = this.exec(this.buf);
		if (res !== "wait") this.buf = "";
		if (this.mode === "normal") this.clampSafe();
		this.tui.requestRender();
	}
	private clampSafe() {
		try {
			this.clamp();
		} catch {}
	}

	// ---- command parsing / execution ---------------------------------------
	private exec(buf: string): "wait" | "done" {
		let i = 0;
		const num = () => {
			const m = /^[1-9]\d*/.exec(buf.slice(i));
			if (!m) return 1;
			i += m[0].length;
			return parseInt(m[0], 10);
		};
		const c1 = num();
		if (i >= buf.length) return "wait";
		let op: string | null = null;
		let c2 = 1;
		if ("dcy".includes(buf[i]!)) {
			op = buf[i]!;
			i++;
			c2 = num();
		}
		const cmd = buf.slice(i);
		if (!cmd) return "wait";
		const f = cmd[0]!;
		if ("fFtTr".includes(f) && cmd.length < 2) return "wait";
		if (f === "g" && cmd.length < 2) return "wait";
		if (op && "ia".includes(f) && cmd.length < 2) return "wait";
		const count = c1 * c2;
		return op ? this.execOp(op, cmd, count) : this.execCmd(cmd, count);
	}

	/** Compute a charwise motion on the current line. */
	private motion(cmd: string, count: number): { to: number; incl: boolean } | null {
		const { line, col } = this.getCursor();
		const s = this.lines()[line]!;
		const f = cmd[0]!;
		switch (f) {
			case "h": return { to: Math.max(0, col - count), incl: false };
			case "l": return { to: Math.min(s.length, col + count), incl: false };
			case "0": return { to: 0, incl: false };
			case "^": return { to: Math.max(0, s.search(/\S/)), incl: false };
			case "$": return { to: Math.max(0, s.length - 1), incl: true };
			case "w": return { to: wordFwd(s, col, count), incl: false };
			case "b": return { to: wordBack(s, col, count), incl: false };
			case "e": return { to: wordEnd(s, col, count), incl: true };
			case "f": case "t": {
				let idx = col;
				for (let i = 0; i < count; i++) {
					idx = s.indexOf(cmd[1]!, idx + 1);
					if (idx < 0) return null;
				}
				return { to: f === "t" ? idx - 1 : idx, incl: true };
			}
			case "F": case "T": {
				let idx = col;
				for (let i = 0; i < count; i++) {
					idx = idx > 0 ? s.lastIndexOf(cmd[1]!, idx - 1) : -1;
					if (idx < 0) return null;
				}
				return { to: f === "T" ? idx + 1 : idx, incl: false };
			}
		}
		return null;
	}

	private execOp(op: string, cmd: string, count: number): "done" {
		const { line, col } = this.getCursor();
		const ls = this.lines();
		const s = ls[line]!;
		const last = ls.length - 1;
		let range: Range | null = null;
		let linewise: { l1: number; l2: number } | null = null;

		if (cmd === op) linewise = { l1: line, l2: Math.min(last, line + count - 1) };
		else if (cmd === "j") linewise = { l1: line, l2: Math.min(last, line + count) };
		else if (cmd === "k") linewise = { l1: Math.max(0, line - count), l2: line };
		else if (cmd === "G") linewise = { l1: line, l2: last };
		else if (cmd === "gg") linewise = { l1: 0, l2: line };
		else if (cmd === "iw" || cmd === "aw") {
			if (s.length === 0) return "done";
			const k = cls(s[col]);
			let a = col;
			while (a > 0 && cls(s[a - 1]) === k) a--;
			let e = runEnd(s, col);
			if (cmd === "aw") {
				const before = e;
				while (e + 1 < s.length && cls(s[e + 1]) === 0 && k !== 0) e++;
				if (e === before && k !== 0) while (a > 0 && cls(s[a - 1]) === 0) a--;
			}
			range = { a: this.off(line, a), b: this.off(line, e + 1) };
		} else {
			let m: { to: number; incl: boolean } | null;
			if (op === "c" && cmd === "w" && cls(s[col]) !== 0) {
				let e = runEnd(s, col);
				if (count > 1) e = wordEnd(s, e, count - 1);
				m = { to: e, incl: true };
			} else m = this.motion(cmd, count);
			if (!m) return "done";
			if (m.to >= col) range = { a: this.off(line, col), b: this.off(line, Math.min(s.length, m.incl ? m.to + 1 : m.to)) };
			else range = { a: this.off(line, m.to), b: this.off(line, col) };
		}

		if (linewise) {
			const text = ls.slice(linewise.l1, linewise.l2 + 1).join("\n");
			this.reg = { text, linewise: true };
			if (op === "y") {
				this.moveTo(linewise.l1, op === "y" && linewise.l1 === line ? col : 0);
				return "done";
			}
			if (op === "c") {
				this.deleteRange({ a: this.off(linewise.l1, 0), b: this.off(linewise.l2, ls[linewise.l2]!.length) });
				this.setMode("insert");
				return "done";
			}
			this.deleteRange(this.lineRange(linewise.l1, linewise.l2));
			const l = Math.min(linewise.l1, this.lines().length - 1);
			this.moveTo(l, Math.max(0, this.lines()[l]!.search(/\S/)));
			return "done";
		}
		if (!range) return "done";
		this.reg = { text: this.slice(range), linewise: false };
		if (op === "y") {
			this.moveOff(range.a);
			return "done";
		}
		this.deleteRange(range);
		if (op === "c") this.setMode("insert");
		return "done";
	}

	private execCmd(cmd: string, count: number): "done" {
		const { line, col } = this.getCursor();
		const ls = this.lines();
		const s = ls[line]!;
		const last = ls.length - 1;
		const f = cmd[0]!;

		const simple = this.motion(cmd, count);
		if (simple && cmd !== "g") {
			const to = Math.max(0, Math.min(simple.to, s.length - 1));
			this.moveTo(line, to);
			return "done";
		}
		switch (cmd) {
			case "j": case "k": {
				const target = Math.max(0, Math.min(last, line + (cmd === "j" ? count : -count)));
				this.moveTo(target, Math.min(col, Math.max(0, ls[target]!.length - 1)));
				return "done";
			}
			case "gg": this.moveTo(0, 0); return "done";
			case "G": this.moveTo(last, 0); return "done";
			case "i": this.setMode("insert"); return "done";
			case "a": if (s.length > 0) this.raw(K.right); this.setMode("insert"); return "done";
			case "I": this.moveTo(line, Math.max(0, s.search(/\S/))); this.setMode("insert"); return "done";
			case "A": this.raw(K.end); this.setMode("insert"); return "done";
			case "o": this.raw(K.end); this.insertAt("\n"); this.setMode("insert"); return "done";
			case "O": this.raw(K.home); this.insertAt("\n"); this.raw(K.up); this.setMode("insert"); return "done";
			case "x": return this.execOp("d", "l", count);
			case "X": return this.execOp("d", "h", count);
			case "D": return this.execOp("d", "$", 1);
			case "C": return this.execOp("c", "$", 1);
			case "s": return this.execOp("c", "l", count);
			case "S": return this.execOp("c", "c", count);
			case "Y": return this.execOp("y", "y", count);
			case "u": for (let i = 0; i < count; i++) this.raw(K.undo); return "done";
			case "p": case "P": {
				if (!this.reg.text) return "done";
				const t = this.reg.text;
				if (this.reg.linewise) {
					const block = Array(count).fill(t).join("\n");
					if (cmd === "p") {
						this.raw(K.end);
						this.insertAt("\n" + block);
						this.moveTo(this.getCursor().line - block.split("\n").length + 1, 0);
					} else {
						this.raw(K.home);
						this.insertAt(block + "\n");
						this.moveTo(line, 0);
					}
				} else {
					const text = t.repeat(count);
					if (cmd === "p" && s.length > 0) this.raw(K.right);
					this.insertAt(text);
					this.raw(K.left);
				}
				return "done";
			}
		}
		if (f === "r" && cmd.length === 2) {
			if (col + count > s.length) return "done";
			this.deleteRange({ a: this.off(line, col), b: this.off(line, col + count) });
			this.insertAt(cmd[1]!.repeat(count));
			this.raw(K.left);
			return "done";
		}
		return "done"; // unknown command: swallow
	}

	// ---- rendering ---------------------------------------------------------
	render(width: number): string[] {
		const lines = super.render(width);
		if (lines.length === 0) return lines;
		const label = this.mode === "normal" ? ` NORMAL${this.buf ? " " + this.buf : ""} ` : " INSERT ";
		const last = lines.length - 1;
		if (visibleWidth(lines[last]!) >= label.length) {
			lines[last] = truncateToWidth(lines[last]!, width - label.length, "") + label;
		}
		return lines;
	}
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		ctx.ui.setEditorComponent((tui, theme, kb) => new VimEditor(tui, theme, kb));
	});
}
