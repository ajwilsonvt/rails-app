require 'test_helper'

class CraftWorkshopTest < ActiveSupport::TestCase
  def params(input, pipeline_json)
    ActionController::Parameters.new(input: input, pipeline: pipeline_json)
  end

  test 'applies add, undo, redo and reset' do
    workshop = CraftWorkshop.new('abc')
                            .apply('add', operation: 'upcase')
                            .apply('add', operation: 'append', argument: '!')
    assert_equal 'ABC!', workshop.preview.output
    assert_equal 'ABC', workshop.apply('undo').preview.output
    assert_equal 'ABC!', workshop.apply('undo').apply('redo').preview.output
    assert workshop.apply('reset').pipeline.empty?
  end

  test 'round-trips through form params' do
    original = CraftWorkshop.new('abc').apply('add', operation: 'reverse')
    restored = CraftWorkshop.from_params(params('abc', original.serialized_pipeline))
    assert_nil restored.error
    assert_equal 'cba', restored.preview.output
  end

  test 'tampered or garbled pipeline JSON resets with a message' do
    ['not json', '{"version":1,"steps":[{"op":"system"}]}', ''].each do |raw|
      workshop = CraftWorkshop.from_params(params('abc', raw))
      assert workshop.pipeline.empty?
      assert_match(/reset/, workshop.error)
    end
  end

  test 'invalid step arguments become user-facing errors' do
    workshop = CraftWorkshop.new('abc').apply('add', operation: 'truncate', argument: 'many')
    assert_match(/whole number/, workshop.error)
    assert workshop.pipeline.empty?
  end

  test 'unknown commands and operations are reported' do
    assert_equal 'Unknown action.', CraftWorkshop.new('x').apply('drop_tables').error
    assert_match(/unknown operation/, CraftWorkshop.new('x').apply('add', operation: 'eval').error)
  end

  test 'oversized input is refused before any step runs' do
    workshop = CraftWorkshop.new('x' * (Craft::MAX_INPUT_LENGTH + 1))
    assert_match(/limited/, workshop.error)
    assert_nil workshop.preview
  end
end
