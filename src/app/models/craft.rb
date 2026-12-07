# One immutable version of a named text: the input and the steps applied to it.
# Saving the same title again adds the next version. The output is always
# computed from the input and the steps.
class Craft < ApplicationRecord
  MAX_INPUT_LENGTH = 1_000
  DISALLOWED_CONTROL_CHARACTERS = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/

  serialize :pipeline, coder: JSON

  before_validation :compute_output
  before_create :assign_version
  before_update { raise ActiveRecord::ReadOnlyRecord, 'saved versions never change' }

  validates :title, presence: true, length: { maximum: 80 }
  validates :input, presence: true, length: { maximum: MAX_INPUT_LENGTH }
  validate :input_is_plain_text

  scope :versions_of, ->(title) { where(title: title).order(:version) }

  def label
    "#{title} (v#{version})"
  end

  def previous_version
    Craft.where(title: title, version: ...version).order(:version).last
  end

  def craft_pipeline
    StringCraft::Pipeline.from_h(pipeline)
  end

  def preview
    craft_pipeline.preview(input)
  end

  private

  # Two simultaneous saves would pick the same number; the unique index rejects one.
  def assign_version
    self.version = Craft.where(title: title).maximum(:version).to_i + 1
  end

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
    elsif input.match?(DISALLOWED_CONTROL_CHARACTERS)
      errors.add(:input, 'must not contain control characters')
    end
  end
end
