import { createElement, useEffect, useRef } from "react";
import { EditorView } from "@codemirror/view";
import { Annotation, EditorState, Transaction } from "@codemirror/state";

// Changes from setTextKeepingSelection carry this, so onChange leaves them out.
const fromOutside = Annotation.define();

const create = (mkEffectFn1, parent, { doc, extensions = [], onChange }) => {
  const listening = onChange === undefined ? [] : [
    EditorView.updateListener.of((update) => {
      if (update.docChanged && !update.transactions.some((t) => t.annotation(fromOutside)))
        mkEffectFn1(onChange)(update.state.doc.toString());
    }),
  ];
  return new EditorView({ parent, state: EditorState.create({ doc: doc ?? "", extensions: [extensions, listening] }) });
};

export const createEditorImpl = (mkEffectFn1, parent, options) => {
  const view = create(mkEffectFn1, parent, options);
  if (options.onReady !== undefined) mkEffectFn1(options.onReady)(view);
  return view;
};

// The editor is made once; onChange goes through a ref so the latest render's is called.
export const codeMirrorImpl = function CodeMirror({ options, mkEffectFn1 }) {
  const parent = useRef(null);
  const latest = useRef(options.onChange);
  latest.current = options.onChange;
  useEffect(() => {
    const onChange = options.onChange === undefined ? undefined : (text) => () => latest.current?.(text)();
    const view = create(mkEffectFn1, parent.current, { ...options, onChange });
    if (options.onReady !== undefined) mkEffectFn1(options.onReady)(view);
    return () => view.destroy();
  }, []);
  return createElement("div", { ref: parent, className: options.className });
};

export const getTextImpl = (view) => view.state.doc.toString();

export const setTextKeepingSelectionImpl = (text, view) => {
  const before = view.state.doc.toString();
  if (before === text) return;
  let start = 0;
  while (start < before.length && start < text.length && before[start] === text[start]) start++;
  let endBefore = before.length;
  let endAfter = text.length;
  while (endBefore > start && endAfter > start && before[endBefore - 1] === text[endAfter - 1]) {
    endBefore--;
    endAfter--;
  }
  view.dispatch({
    changes: { from: start, to: endBefore, insert: text.slice(start, endAfter) },
    annotations: [fromOutside.of(true), Transaction.addToHistory.of(false)],
  });
};

export const focusImpl = (view) => view.focus();

export const destroyImpl = (view) => view.destroy();
