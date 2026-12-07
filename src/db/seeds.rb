# Demo library: `bin/rails db:seed` (or bin/dev on first run) loads these.
# Every craft is built through the gem, so the seeds double as usage examples.
demos = [
  ['Shouted greeting', '  hello, workshop  ', [[:trim], [:upcase], [:append, '!']]],
  ['Headline from notes', 'release notes:   faster previews,  undo   and redo', [[:squeeze], [:titlecase], [:truncate, 30]]],
  ['Emoji-safe mirror', "café \u{1F44B}\u{1F3FD} résumé", [[:reverse]]],
  ['Quoted', 'measure twice, cut once', [[:prepend, "“"], [:append, "”"]]]
]

# A second version of one text, so version comparison has something to show.
demos << ['Quoted', 'measure twice, then cut once', [[:titlecase], [:prepend, "“"], [:append, "”"]]]

demos.each do |title, input, steps|
  pipeline = steps.inject(StringCraft::Pipeline.new) { |p, (name, argument)| p.add(name, argument) }
  next if Craft.exists?(title: title, input: input)
  Craft.create!(title: title, input: input, pipeline: pipeline.to_h)
end
