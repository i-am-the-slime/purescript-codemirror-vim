# purescript-codemirror-vim

A text editor with proper vim in your React app, from PureScript. It's a small binding to [CodeMirror 6](https://codemirror.net) with [@replit/codemirror-vim](https://github.com/replit/codemirror-vim): motions, text objects, counts, registers, visual mode, `:s`, `.`, `/`, the lot. Plus Markdown, a theme made of your CSS variables, and a way to take changes from outside without the cursor jumping around.

```purescript
import CodeMirror.Vim (DocText(..), ExCommandName(..), codeMirror)
import CodeMirror.Vim.Extension (drawSelection, exCommand, history, lineWrapping, markdown, vim)

notes :: { text :: String, save :: Effect Unit, changed :: DocText -> Effect Unit } -> JSX
notes { text, save, changed } = codeMirror
  { doc: DocText text
  , extensions:
      [ vim
      , drawSelection
      , history
      , markdown
      , lineWrapping
      , exCommand { name: ExCommandName "write", short: ExCommandName "w", run: save }
      ]
  , onChange: changed
  }
```

All options are optional. `doc` and `extensions` are read once when the editor appears; `onChange` can change from render to render and the editor calls the latest one. `onReady` hands you the `EditorView` for the rest:

- `getText`, `focus`, `destroy`
- `setTextKeepingSelection` replaces only the part that differs, so the cursor, the selection and vim's marks stay where they were. It doesn't call `onChange` and undo doesn't take it back. Handy when the server merged someone else's edit into your document.

`createEditor element options` makes one outside React.

## Vim

Put `vim` first, so its keys win, and add `drawSelection` or visual mode looks wrong. `history` gives you `u` and `ctrl-r`. A change and what you type after it (`cw`, `o`, `s`, …) is one undo step, like in vim.

`exCommand` adds an ex command to this editor only. Vim's ex commands are global, so two editors on a page can both have their own `:w`.

## Looks

```purescript
theme { background: CssValue "var(--bg)", foreground: CssValue "var(--text)", caret: CssValue "var(--accent)", fontFamily: CssValue "\"Berkeley Mono\", ui-monospace, monospace" }
highlighting { heading: CssValue "var(--text-strong)", link: CssValue "var(--accent)", tagName: CssValue "var(--accent)" }
```

Give it CSS variables and light and dark mode just work. Leave out what you don't care about. Headings and strong text are bold, emphasis italic.

`markdown` knows HTML (or JSX) tags and YAML frontmatter, which gets the `comment` colour instead of turning into a heading.

`markMatches regex (ClassName "note")` puts a class on everything the regex finds in the whole document, across lines too. Nice for making `<Note …>…</Note>` stand out a bit.

## Getting it

React 18+ and the CodeMirror packages:

```bash
bun add @codemirror/view @codemirror/state @codemirror/commands @codemirror/language @codemirror/lang-markdown @lezer/highlight @replit/codemirror-vim
```

`bun run test` builds it and runs the specs (headless, with happy-dom).
