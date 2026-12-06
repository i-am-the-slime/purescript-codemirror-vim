import { Vim, getCM } from "@replit/codemirror-vim";
import { EditorSelection } from "@codemirror/state";

// Keys as vim reads them: "gg", "/word<CR>", "cw", "<Esc>" …. Text in insert mode, and in the
// prompt of / or :, goes where typing would put it.
export const pressImpl = (keys, view) => {
  const cm = getCM(view);
  for (const key of keys.match(/<[^>]+>|./g)) {
    const prompt = view.dom.querySelector(".cm-vim-panel input");
    if (prompt !== null) {
      if (key === "<CR>" || key === "<Esc>") {
        const keyCode = key === "<CR>" ? 13 : 27;
        prompt.dispatchEvent(Object.assign(new KeyboardEvent("keydown", { key: key === "<CR>" ? "Enter" : "Escape", bubbles: true }), { keyCode }));
      } else prompt.value += key;
    } else if (cm.state.vim.insertMode && !key.startsWith("<")) {
      const at = view.state.selection.main.head;
      view.dispatch({ changes: { from: at, insert: key }, selection: EditorSelection.cursor(at + key.length), userEvent: "input.type" });
    } else Vim.handleKey(cm, key, "user");
  }
};

export const exImpl = (command, view) => Vim.handleEx(getCM(view), command);

export const cursorImpl = (view) => view.state.selection.main.head;

export const newElementImpl = () => document.body.appendChild(document.createElement("div"));

export const marksImpl = (className, view) => [...view.dom.querySelectorAll("." + className)].map((e) => e.textContent);
