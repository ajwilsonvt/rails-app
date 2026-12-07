require 'string_craft/version'
require 'string_craft/errors'
require 'string_craft/operation'
require 'string_craft/operations'
require 'string_craft/registry'
require 'string_craft/step'
require 'string_craft/pipeline'
require 'string_craft/myers'
require 'string_craft/diff'

# Composable, previewable, undoable string transformations.
#
#   pipeline = StringCraft::Pipeline.new.add(:trim).add(:append, '!')
#   pipeline.call('  hello ')  # => "hello!"
module StringCraft
  # The original single-purpose API: returns a new string with the suffix
  # appended. The receiver is never modified and String is never patched.
  def self.append(text, suffix)
    Pipeline.new.add(:append, suffix).call(text)
  end
end
