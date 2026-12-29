// opencode adapter for the shared status bar in agents/status-bar.mjs
import { Plugin } from "@opencode/plugin/tui"
import { createSignal, For, Show } from "solid-js"
import { statusBar } from "../../../agents/status-bar.mjs"

export default Plugin.define({
  id: "status-bar",
  setup(context) {
    const { data, ui } = context

    function StatusBar(props) {
      const [width, setWidth] = createSignal(0)

      // the built-in footer this replaces is also where opencode shows these
      const hint = () => {
        if (props.footer.mode === "shell") return "esc exit shell mode"
        const id = props.footer.sessionID
        if (id && data.session.status(id) === "running") return "● esc esc interrupt"
      }

      const segments = () => {
        const id = props.footer.sessionID
        const location = (id && data.session.get(id)?.location) || context.location || data.location.default()
        const selected = ui.model.current()
        const model = data.location.model
          .list(location)
          ?.find((m) => m.providerID === selected?.providerID && m.id === selected?.modelID)
        const last = id && data.session.message.list(id)?.findLast((m) => m.type === "assistant" && m.tokens)
        const used = last && last.tokens

        return statusBar(
          {
            cwd: location?.directory ?? process.cwd(),
            branch: data.location.vcs.info(location)?.branch?.current,
            model: selected?.modelID,
            level: selected?.variant,
            cost: id ? data.session.cost(id) : undefined,
            tokens: used ? used.input + used.output + used.reasoning + used.cache.read + used.cache.write : undefined,
            max: model?.limit?.context,
          },
          width(),
        )
      }

      const color = (name) => {
        const { text } = context.theme
        return (
          { accent: text.action.primary.selected, text: text.base, muted: text.muted, dim: text.faint }[name] ??
          text.feedback[name].base
        )
      }

      return (
        <box width="100%" height={1} flexDirection="row" gap={2}>
          <Show when={hint()}>
            <text flexShrink={0} fg={color("warning")}>
              {hint()}
            </text>
          </Show>
          <box
            flexGrow={1}
            flexShrink={1}
            flexBasis={0}
            overflow="hidden"
            onSizeChange={function () {
              setWidth(this.width)
            }}
          >
            <text height={1} wrapMode="none">
              <For each={segments()}>{([name, text]) => <span style={{ fg: color(name) }}>{text}</span>}</For>
            </text>
          </box>
        </box>
      )
    }

    return ui.slot({ replace: "prompt.footer", render: (footer) => <StatusBar footer={footer} /> })
  },
})
