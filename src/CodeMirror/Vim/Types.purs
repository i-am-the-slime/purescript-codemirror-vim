-- | The words the binding speaks in: the document's text, CSS classes and values, ex command names.
module CodeMirror.Vim.Types
  ( DocText(..)
  , ClassName(..)
  , CssValue(..)
  , ExCommandName(..)
  ) where

import Prelude

import Data.Newtype (class Newtype)

-- | The whole document as one string, lines separated by `\n`.
newtype DocText = DocText String

derive instance Newtype DocText _
derive newtype instance Eq DocText
derive newtype instance Show DocText

newtype ClassName = ClassName String

derive instance Newtype ClassName _
derive newtype instance Eq ClassName
derive newtype instance Show ClassName

-- | Anything CSS takes as a value: `"#fff"`, `"var(--bg)"`, `"0.9rem"`, `"\"Berkeley Mono\", monospace"`.
newtype CssValue = CssValue String

derive instance Newtype CssValue _
derive newtype instance Eq CssValue
derive newtype instance Show CssValue

-- | What you type after `:`, like `write` (or its short form `w`).
newtype ExCommandName = ExCommandName String

derive instance Newtype ExCommandName _
derive newtype instance Eq ExCommandName
derive newtype instance Show ExCommandName
