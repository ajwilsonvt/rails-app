require 'test_helper'

class OperationsTest < Minitest::Test
  def run_op(name, text, argument = nil)
    StringCraft::Pipeline.new.add(name, argument).call(text)
  end

  def test_append_and_prepend
    assert_equal 'hello world', run_op(:append, 'hello', ' world')
    assert_equal '>> note', run_op(:prepend, 'note', '>> ')
  end

  def test_append_does_not_mutate_or_patch_string
    original = 'keep'
    StringCraft.append(original, '!')
    assert_equal 'keep', original
    refute_respond_to original, :string_append
  end

  def test_whitespace_operations
    assert_equal 'a b', run_op(:trim, "  a b \n")
    assert_equal ' a b c ', run_op(:squeeze, "  a \t b\n\nc  ")
  end

  def test_case_operations_handle_non_ascii
    assert_equal 'ÉCOLE', run_op(:upcase, 'école')
    assert_equal 'straße', run_op(:downcase, 'STRAßE')
    assert_equal 'Hello  World', run_op(:titlecase, 'hello  WORLD')
  end

  def test_reverse_keeps_grapheme_clusters_whole
    assert_equal 'cba', run_op(:reverse, 'abc')
    assert_equal "éa", run_op(:reverse, "aé")
    family = "\u{1F468}‍\u{1F469}‍\u{1F467}"
    assert_equal "#{family}x", run_op(:reverse, "x#{family}")
  end

  def test_truncate_counts_graphemes_and_adds_an_ellipsis
    assert_equal 'short', run_op(:truncate, 'short', '10')
    assert_equal "abc…", run_op(:truncate, 'abcdefg', 4)
    assert_equal "é…", run_op(:truncate, "ééé", 2)
    assert_equal '', run_op(:truncate, 'abc', 0)
  end

  def test_argument_validation
    assert_raises(StringCraft::InvalidArgument) { run_op(:append, 'x', '') }
    assert_raises(StringCraft::InvalidArgument) { run_op(:append, 'x', 'y' * 51) }
    assert_raises(StringCraft::InvalidArgument) { run_op(:trim, 'x', 'unexpected') }
    assert_raises(StringCraft::InvalidArgument) { run_op(:truncate, 'x', '-1') }
    assert_raises(StringCraft::InvalidArgument) { run_op(:truncate, 'x', '1.5') }
    assert_raises(StringCraft::InvalidArgument) { run_op(:truncate, 'x', '0x10') }
  end

  def test_every_registered_operation_runs_on_empty_and_unicode_input
    StringCraft::Registry.default.each do |operation|
      argument = { none: nil, text: '-', count: 3 }.fetch(operation.argument_kind)
      ['', "café \u{1F600} näive"].each do |input|
        output = run_op(operation.name, input, argument)
        assert_kind_of String, output
        assert output.valid_encoding?, "#{operation.name} produced invalid encoding"
      end
    end
  end
end
