# How String Workshop works

String Workshop is a Rails 8.1 app for building text transformations from small steps, such as *trim → title case → append "!"*. You can watch each stage, undo and redo, and save the result. This document explains the pieces worth studying: a local gem with a clean boundary, an immutable undoable pipeline, treating form state as untrusted, Unicode-correct text handling, and configuration that keeps secrets out of the repository.

## 1. A local gem with a hard boundary

All text logic lives in `gems/string_craft`, a self-contained gem with its own gemspec, tests, changelog, and README. The Rails app depends on it by path:

```ruby
gem 'string_craft', path: '../gems/string_craft'
```

Bundler's `path:` source treats a folder like any released gem. It is resolved, locked in `Gemfile.lock`, and auto-required. The gem can therefore be extracted and published later without touching the app.

The boundary is deliberate:

- **The gem knows nothing about Rails.** It has no ActiveSupport and no runtime dependencies, so its tests run with plain `ruby` and Minitest in milliseconds.
- **The app never transforms text itself.** Controllers and views only build pipelines, store their plain-data form, and render previews.
- **No monkey-patching.** The prototype added `String#string_append`, a global change visible to every library in the process. The gem now exposes `StringCraft.append(text, suffix)` and a pipeline API, and leaves `String` alone.

## 2. Operations, a registry, and steps

Three small types model the domain:

- **`Operation`** describes one kind of transformation: a stable name, a label, an argument kind (`:none`, `:text`, or `:count`), and a block that does the work. It also validates and normalizes its argument. Text is capped at 50 characters, and counts must be decimal integers from 0 to 10,000 (`Integer('0x10', 10)` is rejected, unlike `to_i`).
- **`Registry`** is the single list of what may appear in a pipeline. Lookup by name is the only way to obtain an operation, so a name that isn't registered cannot be executed, no matter where it came from.
- **`Step`** is an operation paired with a validated argument, e.g. *Append "!"*. It is immutable, compared by value, and serializes to `{ 'op' => 'append', 'arg' => '!' }`.

Adding an operation means writing one line in `Operations::ALL`. A test iterates over the registry, so the new operation is automatically exercised on empty and Unicode input.

## 3. An immutable pipeline with an undo cursor

A `Pipeline` is a list of steps plus a **cursor**:

```
steps:  [trim] [upcase] [append "!"]
cursor:                ^  (2: the first two steps are active, the third can be redone)
```

- **undo** moves the cursor left and **redo** moves it right. Nothing is deleted, so undo never loses work.
- **add** truncates everything after the cursor, then appends. That matches every editor's behavior: a new action after an undo discards the old redo branch.
- **preview(input)** runs only the active steps and records the text after each one. The workshop's stage-by-stage table comes from that list.

Every method returns a **new** pipeline, and every pipeline is frozen. Undo needs no copying or diffing, because the previous state is just the previous value. The pipeline can also be shared between requests, views, and tests without hidden mutation.

## 4. Form state is untrusted input

The workshop is fully server-rendered, with no session state and no JavaScript state. Between requests the pipeline travels as JSON in a hidden form field:

```json
{"version":1,"cursor":2,"steps":[{"op":"trim"},{"op":"upcase"},{"op":"append","arg":"!"}]}
```

Anyone can edit a hidden field, so the server never trusts it. `CraftWorkshop.from_params` rebuilds the pipeline with `Pipeline.from_h`, which validates:

- the format version
- every operation name, against the registry
- every argument, through its operation
- the step count (at most 20) and the cursor range

Anything malformed raises a subclass of `StringCraft::Error`. The workshop then resets with a visible message instead of crashing or executing something unexpected.

The same rule applies when saving. `Craft` stores the input and the pipeline and **recomputes** the output in `before_validation`, so a forged `output` parameter is ignored. A test proves this.

Other safety layers stay in their usual places:

- Rails CSRF protection runs with `protect_from_forgery with: :exception`, and a test switches it on and asserts that a token-less POST is rejected.
- ERB escapes all output, and a test submits `<script>` and checks that only its escaped form appears.
- The model rejects control characters and invalid UTF-8.

## 5. Unicode done properly

"Reverse a string" sounds trivial until the string contains `é` written as `e` plus a combining accent, or a family emoji made of five code points joined by zero-width joiners. Reversing code points tears those apart.

`string_craft` works on **grapheme clusters**, the units a reader perceives as single characters, using Ruby's `\X` regex:

```ruby
text.scan(/\X/).reverse.join
```

Truncation counts graphemes too, and never cuts through a cluster. The comparison page shows why the distinction matters by reporting three different lengths for each text: graphemes, code points, and UTF-8 bytes. For `"é"` written as `e` plus U+0301, they are 1, 2, and 3.

## 6. Versions that never change

Saving under an existing title adds the next version. A saved row cannot be updated, so a comparison made today means the same thing later; deleting a version is still allowed. The version number is assigned on create, and a unique index on `(title, version)` rejects the loser of two simultaneous saves.

Rows saved by the earlier release are numbered by the migration, oldest first within each title. The migration only adds a column and an index, so it reverses cleanly.

## 7. A diff that cannot run away

`StringCraft::Diff` uses **Myers' O(ND) algorithm**, whose cost depends on D, the number of insertions and deletions. Similar texts are fast however long they are; unrelated ones are the expensive case, so the engine is bounded in three steps:

1. Texts of up to 2,000 grapheme clusters are compared by cluster, so an emoji or accented letter is never half-changed.
2. Longer texts, or ones needing more than 1,000 edits, are compared by line, with a note saying why.
3. If even lines exceed the cap, one text is shown replacing the other.

Anything over 100,000 characters is refused. The result is an edit script of keep, insert and delete runs with positions, plus a one-line summary. The page renders changes with `<ins>` and `<del>`, underline and strike-through, and spoken labels, so nothing depends on color.

A test compares the engine with a brute-force longest-common-subsequence on 300 random pairs, which is how "shortest edit script" is checked rather than assumed.

## 8. Secrets and browser policy

No key is tracked. In development and test, Rails generates a local one under the git-ignored `tmp/`. Production must be given `SECRET_KEY_BASE` and fails at boot with a named error if it is missing or short. The Content-Security-Policy allows this origin only, with a nonce for the import map. Typed text is filtered from the logs. The JavaScript is progressive enhancement: theme choice, delete confirmation and hiding the unused argument field.

Ruby 3.4 was chosen over the newer 4.0 line for its longer record with Rails 8.1.

## 9. How it's tested

- **Gem tests (Minitest)** cover every operation, the pipeline, serialization, and the diff on combining marks, ZWJ emoji, right-to-left text, long input and both fallbacks.
- **Model and service tests** cover output recomputation, immutability and tampered pipelines.
- **Integration tests** drive HTTP requests: build, save, version, compare, escaping and CSRF.
