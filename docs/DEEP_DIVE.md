# How String Workshop works

String Workshop is a Rails 5 app for building text transformations from small steps, such as *trim → title case → append "!"*. You can watch each stage, undo and redo, and save the result. This document explains the pieces worth studying: a local gem with a clean boundary, an immutable undoable pipeline, treating form state as untrusted, Unicode-correct text handling, and configuration that keeps secrets out of the repository.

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

## 6. Secrets come from the environment

Signed cookies need a `secret_key_base`. The repository tracks none:

- `config/secrets.yml` reads `ENV["SECRET_KEY_BASE"]` in development and production. The test environment uses an obviously fake constant that protects nothing.
- `config/initializers/required_env.rb` fails at boot with a named error if the key is missing or shorter than 64 characters, instead of failing later with a confusing cookie error.
- `bin/dev` creates a git-ignored `.env` on first run, with a fresh key from `SecureRandom.hex(64)` and owner-only permissions. It exports the file into the environment, installs gems, prepares the database, opens the browser, and starts the server. `--dry-run` prints each step without running it.
- `.env.example` documents every variable with a placeholder value.

Local SQLite databases and `.env` are git-ignored, so a clone never contains anyone's data or keys.

## 7. How it's tested

- **Gem unit tests (Minitest)** cover every operation, including combining marks and ZWJ emoji, plus pipeline undo/redo/branching, immutability, serialization round trips, and a table of hostile `from_h` inputs.
- **Model and service tests** cover output recomputation, validation, tampered pipelines, and argument errors becoming user-facing messages.
- **Integration tests** drive real HTTP requests through the router: build → undo → redo → save → library → reopen → delete, plus compare, empty states, escaping, and CSRF.
