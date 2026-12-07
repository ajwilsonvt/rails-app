# A saved piece of text together with the transformation steps applied to it.
# The output is always recomputed from the input and the steps, so a stored
# record can never disagree with what the pipeline produces.
class Craft < ApplicationRecord
  MAX_INPUT_LENGTH = 1_000
  DISALLOWED_CONTROL_CHARACTERS = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/

  serialize :pipeline, JSON

  before_validation :compute_output

  validates :title, presence: true, length: { maximum: 80 }
  validates :input, presence: true, length: { maximum: MAX_INPUT_LENGTH }
  validate :input_is_plain_text

  def craft_pipeline
    StringCraft::Pipeline.from_h(pipeline)
  end

  def preview
    craft_pipeline.preview(input)
  end

  private

  def compute_output
    self.output = craft_pipeline.call(input.to_s)
  rescue StringCraft::Error => e
    self.output = nil
    errors.add(:pipeline, "is invalid: #{e.message}")
  end

  def input_is_plain_text
    return if input.nil?
    if !input.valid_encoding?
      errors.add(:input, 'must be valid UTF-8 text')
    elsif input =~ DISALLOWED_CONTROL_CHARACTERS
      errors.add(:input, 'must not contain control characters')
    end
  end
end
