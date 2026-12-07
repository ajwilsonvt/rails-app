lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'string_craft/version'

Gem::Specification.new do |spec|
  spec.name          = 'string_craft'
  spec.version       = StringCraft::VERSION
  spec.authors       = ['String Craft maintainers']
  spec.summary       = 'Undoable string transformations and a bounded text diff.'
  spec.description   = 'A pure-Ruby pipeline of small text operations with per-step ' \
                       'previews, undo/redo, and a validated plain-data format for storage.'
  spec.license       = 'MIT'
  spec.files         = Dir['lib/**/*.rb', 'README.md', 'CHANGELOG.md', 'LICENSE.txt']
  spec.require_paths = ['lib']
  spec.required_ruby_version = '>= 3.2'

  spec.add_development_dependency 'minitest', '>= 5.20'
  spec.add_development_dependency 'rake', '>= 13.0'
end
