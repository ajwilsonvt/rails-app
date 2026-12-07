lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'string_craft/version'

Gem::Specification.new do |spec|
  spec.name          = 'string_craft'
  spec.version       = StringCraft::VERSION
  spec.authors       = ['String Craft maintainers']
  spec.summary       = 'Composable, previewable, undoable string transformations.'
  spec.description   = 'A pure-Ruby pipeline of small text operations with per-step ' \
                       'previews, undo/redo, and a validated plain-data format for storage.'
  spec.license       = 'MIT'
  spec.files         = Dir['lib/**/*.rb', 'README.md', 'CHANGELOG.md', 'LICENSE.txt']
  spec.require_paths = ['lib']
  spec.required_ruby_version = '>= 2.2.2'

  spec.add_development_dependency 'minitest', '~> 5.10'
  spec.add_development_dependency 'rake', '>= 10.0'
end
