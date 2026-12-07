require 'test_helper'

class TextComparisonTest < ActiveSupport::TestCase
  test 'counts graphemes, code points and bytes separately' do
    comparison = TextComparison.new("é", 'e')
    graphemes, code_points, bytes = comparison.measures.first(3)
    assert_equal [1, 1], [graphemes.left, graphemes.right]
    assert_equal [2, 1], [code_points.left, code_points.right]
    assert_equal [3, 1], [bytes.left, bytes.right]
  end

  test 'reports shared prefix and suffix' do
    comparison = TextComparison.new('workshop', 'workbench')
    refute comparison.identical?
    assert_equal 4, comparison.common_prefix_length
    assert_equal 0, comparison.common_suffix_length
    assert TextComparison.new('same', 'same').identical?
  end
end
