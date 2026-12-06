module Test.Vim (press, ex, cursor, newElement, marks) where

import Prelude

import CodeMirror.Vim (EditorView)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Web.DOM (Element)

press :: String -> EditorView -> Effect Unit
press = runEffectFn2 pressImpl

foreign import pressImpl :: EffectFn2 String EditorView Unit

ex :: String -> EditorView -> Effect Unit
ex = runEffectFn2 exImpl

foreign import exImpl :: EffectFn2 String EditorView Unit

cursor :: EditorView -> Effect Int
cursor = runEffectFn1 cursorImpl

foreign import cursorImpl :: EffectFn1 EditorView Int

newElement :: Effect Element
newElement = newElementImpl

foreign import newElementImpl :: Effect Element

-- | The text of each element with the class, as the editor draws it.
marks :: String -> EditorView -> Effect (Array String)
marks = runEffectFn2 marksImpl

foreign import marksImpl :: EffectFn2 String EditorView (Array String)
