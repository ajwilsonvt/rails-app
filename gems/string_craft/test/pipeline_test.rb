require 'test_helper'

class PipelineTest < Minitest::Test
  def pipeline
    StringCraft::Pipeline.new.add(:trim).add(:upcase).add(:append, '!')
  end

  def test_preview_records_every_intermediate_value
    preview = pipeline.preview('  hi there ')
    assert_equal ['hi there', 'HI THERE', 'HI THERE!'], preview.stages.map(&:output)
    assert_equal 'HI THERE!', preview.output
    assert_equal '  hi there ', preview.input
  end

  def test_empty_pipeline_is_identity
    assert_equal 'same', StringCraft::Pipeline.new.call('same')
    assert StringCraft::Pipeline.new.empty?
  end

  def test_undo_and_redo_move_the_cursor
    undone = pipeline.undo.undo
    assert_equal 'hi', undone.call(' hi ')
    assert undone.can_redo?
    assert_equal 'HI!', undone.redo.redo.call(' hi ')
    refute pipeline.can_redo?
  end

  def test_adding_after_undo_discards_redo_history
    branched = pipeline.undo.add(:append, '?')
    assert_equal 3, branched.steps.length
    refute branched.can_redo?
    assert_equal 'HI?', branched.call(' hi ')
  end

  def test_pipelines_are_immutable
    original = pipeline
    original.undo
    original.add(:reverse)
    assert_equal 3, original.cursor
    assert original.frozen?
    assert original.steps.frozen?
  end

  def test_undo_and_redo_at_the_edges_raise
    assert_raises(StringCraft::InvalidPipeline) { StringCraft::Pipeline.new.undo }
    assert_raises(StringCraft::InvalidPipeline) { pipeline.redo }
  end

  def test_serialization_round_trip_keeps_redo_history
    stored = pipeline.undo.to_h
    assert_equal({ 'version' => 1, 'cursor' => 2,
                   'steps' => [{ 'op' => 'trim' }, { 'op' => 'upcase' }, { 'op' => 'append', 'arg' => '!' }] }, stored)
    restored = StringCraft::Pipeline.from_h(stored)
    assert_equal pipeline.undo, restored
    assert_equal pipeline, restored.redo
  end

  def test_from_h_accepts_symbol_keys
    restored = StringCraft::Pipeline.from_h(version: 1, steps: [{ op: 'reverse' }])
    assert_equal 'cba', restored.call('abc')
  end

  def test_from_h_rejects_untrusted_garbage
    bad_inputs = [
      nil,
      [],
      { 'version' => 2, 'steps' => [] },
      { 'version' => 1, 'steps' => 'trim' },
      { 'version' => 1, 'steps' => ['trim'] },
      { 'version' => 1, 'steps' => [{ 'op' => 'system' }] },
      { 'version' => 1, 'steps' => [{ 'op' => 'append' }] },
      { 'version' => 1, 'steps' => [], 'cursor' => 1 },
      { 'version' => 1, 'steps' => [], 'cursor' => '0' },
      { 'version' => 1, 'steps' => [{ 'op' => 'trim' }] * 21 }
    ]
    bad_inputs.each do |data|
      assert_raises(StringCraft::Error, "expected rejection of #{data.inspect}") do
        StringCraft::Pipeline.from_h(data)
      end
    end
  end

  def test_step_limit_applies_when_adding
    full = (1..StringCraft::Pipeline::MAX_STEPS).inject(StringCraft::Pipeline.new) { |p, _| p.add(:trim) }
    assert_raises(StringCraft::InvalidPipeline) { full.add(:trim) }
  end

  def test_step_descriptions_are_human_readable
    assert_equal ['Trim edges', 'UPPERCASE', 'Append "!"'], pipeline.steps.map(&:description)
  end
end
