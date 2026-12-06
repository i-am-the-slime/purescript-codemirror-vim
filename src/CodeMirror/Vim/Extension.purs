-- | What an editor can do and how it looks: vim, Markdown, wrapped lines, undo, a theme from
-- | CSS values, colours for Markdown, and marks on whatever a regular expression finds.
module CodeMirror.Vim.Extension
  ( Extension
  , vim
  , exCommand
  , history
  , drawSelection
  , lineWrapping
  , lineNumbers
  , markdown
  , Theme
  , theme
  , Highlighting
  , highlighting
  , markMatches
  ) where

import Prelude

import CodeMirror.Vim.Types (ClassName, CssValue, ExCommandName)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.String.Regex (Regex)
import Effect (Effect)
import Prim.Row (class Union)

foreign import data Extension :: Type

-- | Vim: motions, text objects, counts, registers, visual mode, `:s`, `.`, `/`. Put it before the
-- | other extensions so its keys come first, and add `drawSelection` for visual mode.
foreign import vim :: Extension

-- | An ex command of this editor, like `:write` (or `:w`). Vim knows its commands for all
-- | editors on the page; the editor that has it runs this one.
exCommand :: { name :: ExCommandName, short :: ExCommandName, run :: Effect Unit } -> Extension
exCommand = exCommandImpl

foreign import exCommandImpl :: { name :: ExCommandName, short :: ExCommandName, run :: Effect Unit } -> Extension

-- | Undo and redo, with their keys (and vim's `u` and `ctrl-r`).
foreign import history :: Extension

-- | The selection drawn by CodeMirror instead of the browser; vim's visual mode needs it.
foreign import drawSelection :: Extension

foreign import lineWrapping :: Extension

foreign import lineNumbers :: Extension

-- | Markdown with HTML (or JSX) tags in it and YAML frontmatter on top (coloured as `comment`).
foreign import markdown :: Extension

type Theme =
  ( background :: CssValue
  , foreground :: CssValue
  -- | The cursor, vim's block cursor too.
  , caret :: CssValue
  , selection :: CssValue
  , fontFamily :: CssValue
  , fontSize :: CssValue
  , lineHeight :: CssValue
  -- | Around the text.
  , padding :: CssValue
  , gutterBackground :: CssValue
  , gutterForeground :: CssValue
  -- | Vim's `:` and `/` line at the bottom.
  , panelBackground :: CssValue
  )

-- | How the editor looks; what you leave out stays as CodeMirror has it. Give it CSS variables and
-- | it follows your light and dark mode.
theme :: forall given rest. Union given rest Theme => { | given } -> Extension
theme = themeImpl

foreign import themeImpl :: forall given. { | given } -> Extension

type Highlighting =
  ( heading :: CssValue
  , emphasis :: CssValue
  , strong :: CssValue
  , link :: CssValue
  , url :: CssValue
  , code :: CssValue
  , quote :: CssValue
  -- | `#`, `*`, `>`, `---` and other Markdown punctuation.
  , punctuation :: CssValue
  , comment :: CssValue
  , tagName :: CssValue
  , attributeName :: CssValue
  , attributeValue :: CssValue
  )

-- | The colours of the parts of Markdown. Headings and strong text are bold, emphasis italic,
-- | code in the editor's font; the rest is only colour.
highlighting :: forall given rest. Union given rest Highlighting => { | given } -> Extension
highlighting = highlightingImpl

foreign import highlightingImpl :: forall given. { | given } -> Extension

-- | Puts the class on every match of the regular expression in the whole document, across lines
-- | if it matches across lines.
markMatches :: Regex -> ClassName -> Extension
markMatches = runFn2 markMatchesImpl

foreign import markMatchesImpl :: Fn2 Regex ClassName Extension
