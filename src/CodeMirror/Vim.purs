-- | A CodeMirror 6 editor in a React component (or anywhere in the DOM): its text comes in once,
-- | goes out on every change, and can be replaced from outside without losing the cursor.
-- |
-- |     codeMirror { doc: DocText source, extensions: [ vim, history, markdown ], onChange: save }
module CodeMirror.Vim
  ( EditorView
  , EditorOptions
  , codeMirror
  , createEditor
  , getText
  , setTextKeepingSelection
  , focus
  , destroy
  , module CodeMirror.Vim.Types
  ) where

import Prelude

import CodeMirror.Vim.Extension (Extension)
import CodeMirror.Vim.Types (ClassName(..), CssValue(..), DocText(..), ExCommandName(..))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, mkEffectFn1, runEffectFn1, runEffectFn2, runEffectFn3)
import Prim.Row (class Union)
import React.Basic (JSX, ReactComponent, element)
import Web.DOM (Element)

foreign import data EditorView :: Type

type EditorOptions =
  ( doc :: DocText
  , extensions :: Array Extension
  -- | Mark-up for the element around the editor.
  , className :: ClassName
  -- | The text after a change Mark made; not called for `setTextKeepingSelection`.
  , onChange :: DocText -> Effect Unit
  -- | The editor is there; called once.
  , onReady :: EditorView -> Effect Unit
  )

-- | An editor that lives as long as the component. `doc` and `extensions` are read when it
-- | appears; `onChange` may change from render to render and the editor calls the latest.
codeMirror :: forall given rest. Union given rest EditorOptions => { | given } -> JSX
codeMirror options = element codeMirrorImpl { options, mkEffectFn1 }

foreign import codeMirrorImpl :: forall given. ReactComponent { options :: { | given }, mkEffectFn1 :: forall a. (a -> Effect Unit) -> EffectFn1 a Unit }

-- | An editor in an element of your own, outside React.
createEditor :: forall given rest. Union given rest EditorOptions => Element -> { | given } -> Effect EditorView
createEditor = runEffectFn3 createEditorImpl mkEffectFn1

foreign import createEditorImpl :: forall given. EffectFn3 (forall a. (a -> Effect Unit) -> EffectFn1 a Unit) Element { | given } EditorView

getText :: EditorView -> Effect DocText
getText = runEffectFn1 getTextImpl

foreign import getTextImpl :: EffectFn1 EditorView DocText

-- | Replaces only the part that differs from the text the editor has, so the cursor, the
-- | selection and vim's marks move along with the edit instead of jumping. Undo doesn't take it
-- | back, and `onChange` isn't called.
setTextKeepingSelection :: DocText -> EditorView -> Effect Unit
setTextKeepingSelection = runEffectFn2 setTextKeepingSelectionImpl

foreign import setTextKeepingSelectionImpl :: EffectFn2 DocText EditorView Unit

focus :: EditorView -> Effect Unit
focus = runEffectFn1 focusImpl

foreign import focusImpl :: EffectFn1 EditorView Unit

destroy :: EditorView -> Effect Unit
destroy = runEffectFn1 destroyImpl

foreign import destroyImpl :: EffectFn1 EditorView Unit
