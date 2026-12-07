# Changelog

## 0.3.0

- Added `StringCraft::Diff`: a bounded Myers diff over graphemes or lines with an explainable edit script.
- Requires Ruby 3.2 or newer.

## 0.2.0

- Renamed from `sample_gem` to `string_craft`.
- Added the `Pipeline` with per-step preview, undo/redo, and validated plain-data serialization.
- Added operations: prepend, trim, squeeze, upcase, downcase, titlecase, grapheme-aware reverse, truncate.
- Replaced the `String#string_append` monkey-patch with `StringCraft.append(text, suffix)`.
- Added a Minitest suite.

## 0.1.0

- `StringAppender.string_append`: append a fixed suffix to a string. Originally developed as a separate local gem.
