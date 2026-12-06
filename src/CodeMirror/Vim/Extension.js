import { Decoration, EditorView, ViewPlugin, drawSelection as cmDrawSelection, keymap, lineNumbers as cmLineNumbers } from "@codemirror/view";
import { EditorState, Facet, RangeSetBuilder, StateField, Transaction } from "@codemirror/state";
import { defaultKeymap, history as cmHistory, historyKeymap } from "@codemirror/commands";
import { HighlightStyle, syntaxHighlighting } from "@codemirror/language";
import { markdown as cmMarkdown } from "@codemirror/lang-markdown";
import { tags } from "@lezer/highlight";
import { vim as cmVim, Vim, getCM } from "@replit/codemirror-vim";

// In vim a change and what is typed after it (cw, o, s, …) are one undo step. CodeMirror's history
// starts a new step once the cursor moved in between, as vim does when it enters insert mode, so
// typing in an insert started by a change is marked as joining that change.
const insertAfterChange = StateField.define({ create: () => ({ joining: false }), update: (box) => box });

const joinInsertToChange = ViewPlugin.define((view) => {
  const cm = getCM(view);
  const box = view.state.field(insertAfterChange);
  const changed = (e) => {
    box.joining = e.mode === "insert" && cm.curOp != null && cm.curOp.lastChange != null;
  };
  cm?.on("vim-mode-change", changed);
  return { destroy: () => cm?.off("vim-mode-change", changed) };
});

const typedAsPartOfChange = EditorState.transactionFilter.of((tr) => {
  const joining = tr.startState.field(insertAfterChange, false)?.joining;
  if (!joining || !tr.docChanged || !(tr.isUserEvent("input") || tr.isUserEvent("delete")) || tr.isUserEvent("input.type.compose")) return tr;
  return { changes: tr.changes, selection: tr.selection, effects: tr.effects, scrollIntoView: tr.scrollIntoView, annotations: Transaction.userEvent.of("input.type.compose"), filter: false };
});

export const vim = [cmVim(), insertAfterChange, joinInsertToChange, typedAsPartOfChange];

// Vim's ex commands are global; each editor says in this facet which ones it runs.
const exCommands = Facet.define();
const defined = new Set();

export const exCommandImpl = ({ name, short, run }) => {
  if (!defined.has(name)) {
    defined.add(name);
    Vim.defineEx(name, short, (cm) => {
      for (const command of cm.cm6.state.facet(exCommands)) if (command.name === name) command.run();
    });
  }
  return exCommands.of({ name, run });
};

export const history = [cmHistory(), keymap.of([...defaultKeymap, ...historyKeymap])];

export const drawSelection = cmDrawSelection();

export const lineWrapping = EditorView.lineWrapping;

export const lineNumbers = cmLineNumbers();

// YAML frontmatter at the top, `---` to `---`: one block, not a rule and a heading.
const frontmatter = {
  defineNodes: [{ name: "Frontmatter", block: true, style: tags.meta }],
  parseBlock: [{
    name: "Frontmatter",
    before: "HorizontalRule",
    parse(cx, line) {
      if (cx.lineStart !== 0 || line.text.trimEnd() !== "---") return false;
      const start = cx.lineStart;
      while (cx.nextLine()) if (line.text.trimEnd() === "---") break;
      const end = cx.lineStart + line.text.length;
      cx.nextLine();
      cx.addElement(cx.elt("Frontmatter", start, end));
      return true;
    },
  }],
};

export const markdown = cmMarkdown({ extensions: [frontmatter] });

export const themeImpl = (t) => {
  const font = { fontFamily: t.fontFamily, fontSize: t.fontSize, lineHeight: t.lineHeight };
  return EditorView.theme(Object.fromEntries(Object.entries({
    "&": { backgroundColor: t.background, color: t.foreground, fontSize: t.fontSize },
    "&.cm-focused": { outline: "none" },
    ".cm-scroller": font,
    ".cm-content": { caretColor: t.caret, padding: t.padding },
    ".cm-cursor, .cm-dropCursor": { borderLeftColor: t.caret },
    ".cm-fat-cursor": { background: t.caret, color: t.background },
    "&:not(.cm-focused) .cm-fat-cursor": { background: "none", outline: t.caret && `solid 1px ${t.caret}`, color: "transparent" },
    "&.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground, .cm-selectionBackground, .cm-content ::selection": { backgroundColor: t.selection },
    ".cm-gutters": { backgroundColor: t.gutterBackground, color: t.gutterForeground, border: "none" },
    ".cm-panels": { backgroundColor: t.panelBackground, color: t.foreground },
    ".cm-panels input": { color: t.foreground, fontFamily: t.fontFamily },
  }).map(([selector, style]) => [selector, given(style)])));
};

// Only the properties that have a value: what's left out stays as CodeMirror has it.
const given = (style) => Object.fromEntries(Object.entries(style).filter(([, value]) => value !== undefined));

export const highlightingImpl = (c) =>
  syntaxHighlighting(
    HighlightStyle.define([
      { tag: tags.heading, color: c.heading, fontWeight: "bold" },
      { tag: tags.emphasis, color: c.emphasis, fontStyle: "italic" },
      { tag: tags.strong, color: c.strong, fontWeight: "bold" },
      { tag: tags.link, color: c.link },
      { tag: tags.url, color: c.url },
      { tag: tags.monospace, color: c.code },
      { tag: tags.quote, color: c.quote },
      { tag: [tags.processingInstruction, tags.contentSeparator, tags.punctuation, tags.angleBracket], color: c.punctuation },
      { tag: [tags.comment, tags.meta], color: c.comment },
      { tag: tags.tagName, color: c.tagName },
      { tag: tags.attributeName, color: c.attributeName },
      { tag: tags.attributeValue, color: c.attributeValue },
    ].filter((rule) => rule.color !== undefined || rule.fontWeight || rule.fontStyle).map(given)),
  );

export const markMatchesImpl = (regex, className) => {
  const pattern = new RegExp(regex.source, regex.flags.includes("g") ? regex.flags : regex.flags + "g");
  const mark = Decoration.mark({ class: className });
  const marksIn = (doc) => {
    const builder = new RangeSetBuilder();
    const text = doc.toString();
    pattern.lastIndex = 0;
    for (let found = pattern.exec(text); found !== null; found = pattern.exec(text)) {
      if (found[0].length === 0) { pattern.lastIndex++; continue; }
      builder.add(found.index, found.index + found[0].length, mark);
    }
    return builder.finish();
  };
  return ViewPlugin.define(
    (view) => ({
      decorations: marksIn(view.state.doc),
      update(update) {
        if (update.docChanged) this.decorations = marksIn(update.state.doc);
      },
    }),
    { decorations: (plugin) => plugin.decorations },
  );
};
