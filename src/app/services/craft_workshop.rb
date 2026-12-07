# The state of the workshop form: the input text and the pipeline of steps.
#
# The pipeline travels between requests as JSON in a hidden field, so it is
# treated as untrusted on every request and rebuilt through
# StringCraft::Pipeline.from_h, which validates every operation and argument.
class CraftWorkshop
  COMMANDS = %w(add undo redo reset).freeze

  attr_reader :input, :pipeline, :error

  def self.from_params(params)
    input = params[:input].to_s
    begin
      new(input, StringCraft::Pipeline.from_h(JSON.parse(params[:pipeline].to_s)))
    rescue JSON::ParserError, StringCraft::Error
      new(input, StringCraft::Pipeline.new, 'The steps could not be read, so the workshop was reset.')
    end
  end

  def initialize(input = '', pipeline = StringCraft::Pipeline.new, error = nil)
    @input = input
    @pipeline = pipeline
    @error = error || input_error
  end

  def apply(command, operation: nil, argument: nil)
    return self if error
    case command.to_s
    when 'add' then with(pipeline.add(operation.to_s, argument))
    when 'undo' then with(pipeline.undo)
    when 'redo' then with(pipeline.redo)
    when 'reset' then with(StringCraft::Pipeline.new)
    else self.class.new(input, pipeline, 'Unknown action.')
    end
  rescue StringCraft::Error => e
    self.class.new(input, pipeline, e.message)
  end

  # Nil when the input itself is unusable, so the view never runs bad input.
  def preview
    input_error ? nil : pipeline.preview(input)
  end

  def serialized_pipeline
    JSON.generate(pipeline.to_h)
  end

  private

  def with(new_pipeline)
    self.class.new(input, new_pipeline)
  end

  def input_error
    if !input.valid_encoding?
      'Text must be valid UTF-8.'
    elsif input.length > Craft::MAX_INPUT_LENGTH
      "Text is limited to #{Craft::MAX_INPUT_LENGTH} characters."
    end
  end
end
