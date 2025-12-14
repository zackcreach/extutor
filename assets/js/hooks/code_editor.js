import { EditorView, basicSetup } from "codemirror"
import { vim } from "@replit/codemirror-vim"
import { nord } from "@uiw/codemirror-theme-nord"
import { keymap } from "@codemirror/view"
import { EditorState } from "@codemirror/state"
import { elixir } from "codemirror-lang-elixir"

const CodeEditor = {
  mounted() {
    const initialContent = JSON.parse(this.el.dataset.content || '""')
    this.lastCtrlCTime = 0

    this.editor = new EditorView({
      doc: initialContent,
      extensions: [
        vim(),
        basicSetup,
        nord,
        elixir(),
        EditorView.lineWrapping,
        EditorView.updateListener.of((update) => {
          if (update.docChanged) {
            clearTimeout(this.debounceTimer)
            this.debounceTimer = setTimeout(() => {
              const code = update.state.doc.toString()
              this.pushEvent("code_changed", { code })
            }, 500)
          }
        }),
        EditorView.theme({
          "&": { height: "100%", fontSize: "14px" },
          ".cm-scroller": { overflow: "auto" },
          ".cm-content": { minHeight: "300px" }
        })
      ],
      parent: this.el
    })

    this.el.addEventListener("keydown", (event) => {
      if (event.ctrlKey && (event.key === "c" || event.key === "C")) {
        const now = Date.now()
        if (now - this.lastCtrlCTime < 500) {
          event.preventDefault()
          event.stopPropagation()
          this.pushEvent("run_code", {})
          this.lastCtrlCTime = 0
        } else {
          this.lastCtrlCTime = now
        }
      }
    }, true)

    this.handleEvent("set_editor_content", ({ content }) => {
      const currentContent = this.editor.state.doc.toString()
      if (content !== currentContent) {
        this.editor.dispatch({
          changes: { from: 0, to: currentContent.length, insert: content || "" }
        })
      }
    })

    this.handleEvent("focus_editor", () => {
      this.editor.focus()
    })
  },

  updated() {
    // Don't update editor content on LiveView updates
    // The editor maintains its own state
  },

  destroyed() {
    if (this.editor) {
      this.editor.destroy()
    }
  }
}

export default CodeEditor
