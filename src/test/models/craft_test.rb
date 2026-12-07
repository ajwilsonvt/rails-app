require 'test_helper'

class CraftTest < ActiveSupport::TestCase
  def pipeline(*steps)
    steps.inject(StringCraft::Pipeline.new) { |p, (name, argument)| p.add(name, argument) }.to_h
  end

  test 'output is computed from input and pipeline' do
    craft = Craft.create!(title: 'Demo', input: ' hi ', pipeline: pipeline([:trim], [:append, '?']))
    assert_equal 'hi?', craft.reload.output
  end

  test 'a supplied output is ignored in favor of the computed one' do
    craft = Craft.create!(title: 'Demo', input: 'abc', pipeline: pipeline([:reverse]), output: 'forged')
    assert_equal 'cba', craft.output
  end

  test 'fixtures round-trip through the JSON column' do
    assert_equal 'HELLO!', crafts(:shout).preview.output
  end

  test 'rejects missing and oversized fields' do
    craft = Craft.new(title: '', input: 'x' * (Craft::MAX_INPUT_LENGTH + 1), pipeline: pipeline)
    refute craft.valid?
    assert craft.errors[:title].any?
    assert craft.errors[:input].any?
  end

  test 'rejects control characters but allows newlines and tabs' do
    refute Craft.new(title: 'T', input: "bell\a", pipeline: pipeline).valid?
    assert Craft.new(title: 'T', input: "line one\n\tline two", pipeline: pipeline).valid?
  end

  test 'rejects tampered pipelines' do
    craft = Craft.new(title: 'T', input: 'x', pipeline: { 'version' => 1, 'steps' => [{ 'op' => 'eval' }] })
    refute craft.valid?
    assert_match(/unknown operation/, craft.errors[:pipeline].first)
  end

  test 'saved versions are immutable' do
    craft = Craft.create!(title: 'Fixed', input: 'a', pipeline: pipeline)
    assert_raises(ActiveRecord::ReadOnlyRecord) { craft.update!(input: 'b') }
    assert_equal 'a', craft.reload.input
  end
end
