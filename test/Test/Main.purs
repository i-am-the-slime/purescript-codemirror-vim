module Test.Main where

import Prelude

import Prim.Row (class Union)
import CodeMirror.Vim (ClassName(..), DocText(..), EditorOptions, EditorView, ExCommandName(..), createEditor, getText, setTextKeepingSelection)
import CodeMirror.Vim.Extension (Extension, drawSelection, exCommand, history, markMatches, markdown, vim)
import Data.Array (last)
import Data.String.Regex.Flags (noFlags)
import Data.String.Regex.Unsafe (unsafeRegex)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter (consoleReporter)
import Test.Spec.Runner.Node (runSpecAndExitProcess)
import Test.Vim (cursor, ex, marks, newElement, press)

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] spec

spec :: Spec Unit
spec = describe "An editor with vim" do
  it "changes a word found with / and tells onChange" do
    changes <- Ref.new [] # liftEffect
    editor <- editorWith { doc: story, extensions, onChange: \text -> Ref.modify_ (_ <> [ text ]) changes }
    press "gg/Die meisten<CR>cwViele<Esc>" editor # liftEffect
    text <- getText editor # liftEffect
    text `shouldEqual` DocText "---\ntitle: Notizen\n---\n\nViele meisten Notizen entstehen <Anm id=\"a\">nebenbei</Anm>.\n"
    Ref.read changes # liftEffect <#> last >>= shouldEqual (pure text)

  it "undoes a change and what was typed after it with one u, like vim" do
    editor <- editorWith { doc: story, extensions }
    press "gg/Die<CR>cwViele<Esc>u" editor # liftEffect
    getText editor # liftEffect >>= shouldEqual story

  it "undoes typing after i on its own, leaving the change before it" do
    editor <- editorWith { doc: story, extensions }
    press "gg/Die<CR>dwiViele <Esc>u" editor # liftEffect
    getText editor # liftEffect >>= shouldEqual (DocText "---\ntitle: Notizen\n---\n\nmeisten Notizen entstehen <Anm id=\"a\">nebenbei</Anm>.\n")

  it "marks every match, across lines too" do
    editor <- editorWith { doc: DocText "<Anm id=\"a\">eins\nzwei</Anm> und <Anm id=\"b\"/>", extensions }
    marks "note" editor # liftEffect >>= shouldEqual [ "<Anm id=\"a\">eins", "zwei</Anm>", "<Anm id=\"b\"/>" ]

  it "runs the :w of the editor it is typed in" do
    written <- Ref.new 0 # liftEffect
    editor <- editorWith { doc: story, extensions: extensions <> [ exCommand { name: ExCommandName "write", short: ExCommandName "w", run: Ref.modify_ (_ + 1) written } ] }
    other <- editorWith { doc: story, extensions }
    ex "w" editor # liftEffect
    ex "w" other # liftEffect
    Ref.read written # liftEffect >>= shouldEqual 1

  it "takes text from outside with the cursor staying on its word, without onChange or undo" do
    changes <- Ref.new 0 # liftEffect
    editor <- editorWith { doc: story, extensions, onChange: \_ -> Ref.modify_ (_ + 1) changes }
    press "gg/Notizen entstehen<CR>" editor # liftEffect
    before <- cursor editor # liftEffect
    setTextKeepingSelection fromOutside editor # liftEffect
    after <- cursor editor # liftEffect
    (after - before) `shouldEqual` 8
    Ref.read changes # liftEffect >>= shouldEqual 0
    press "u" editor # liftEffect
    getText editor # liftEffect >>= shouldEqual fromOutside
  where
  story = DocText "---\ntitle: Notizen\n---\n\nDie meisten Notizen entstehen <Anm id=\"a\">nebenbei</Anm>.\n"
  fromOutside = DocText "---\ntitle: Notizen\n---\n\nVorher: Die meisten Notizen entstehen <Anm id=\"a\">nebenbei</Anm>.\n"

editorWith :: forall given rest. Union given rest EditorOptions => { | given } -> Aff EditorView
editorWith options = do
  element <- newElement # liftEffect
  createEditor element options # liftEffect

extensions :: Array Extension
extensions = [ vim, drawSelection, history, markdown, markMatches (unsafeRegex "<Anm\\b[^>]*/>|<Anm\\b[^>]*>[\\s\\S]*?</Anm>" noFlags) (ClassName "note") ]
