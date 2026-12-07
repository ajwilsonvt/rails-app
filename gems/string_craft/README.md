# string_craft

Composable, previewable, undoable string transformations in plain Ruby, with no runtime dependencies.

```ruby
require 'string_craft'

pipeline = StringCraft::Pipeline.new
  .add(:trim)
  .add(:titlecase)
  .add(:append, '!')

pipeline.call('  hello world ')          # => "Hello World!"
pipeline.preview('  hi ').stages.map(&:output)
# => ["hi", "Hi", "Hi!"]

pipeline.undo.call('  hi ')               # => "Hi"
StringCraft::Pipeline.from_h(pipeline.to_h) == pipeline  # => true
```

## Operations

| Name        | Argument     | Effect                                         |
|-------------|--------------|------------------------------------------------|
| `append`    | text (≤ 50)  | adds text at the end                           |
| `prepend`   | text (≤ 50)  | adds text at the start                         |
| `trim`      | none         | strips leading and trailing whitespace         |
| `squeeze`   | none         | collapses whitespace runs to single spaces     |
| `upcase`    | none         | Unicode-aware uppercase                        |
| `downcase`  | none         | Unicode-aware lowercase                        |
| `titlecase` | none         | capitalizes each word, keeps spacing           |
| `reverse`   | none         | reverses grapheme clusters, so emoji stay whole |
| `truncate`  | count (≤ 10,000) | shortens to N graphemes with an ellipsis    |

## Comparing texts

```ruby
diff = StringCraft::Diff.new('colour', 'color')
diff.edits.map { |e| [e.kind, e.text] }  # => [[:keep, "colo"], [:delete, "u"], [:keep, "r"]]
diff.summary                              # => "1 character removed."
```

Short texts are compared by grapheme cluster and long ones by line. Texts over 100,000 characters raise `DiffTooLarge`, and very different texts fall back to coarser output with a note.

## Guarantees

- **Immutable:** every `Pipeline` method returns a new pipeline.
- **Safe to deserialize:** `from_h` accepts untrusted data and validates the format version, operation names, arguments, cursor and step count. Every failure raises a subclass of `StringCraft::Error`.
- **No monkey-patching:** `String` is never modified.

## Development

```sh
rake test      # or: ruby -Ilib -Itest -e 'Dir["test/*_test.rb"].each { |f| require "./#{f}" }'
```

## License

MIT. See [LICENSE.txt](LICENSE.txt).
