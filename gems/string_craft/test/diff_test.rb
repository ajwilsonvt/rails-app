require 'test_helper'

class DiffTest < Minitest::Test
  def rebuild(diff, without)
    diff.edits.reject { |edit| edit.kind == without }.map(&:text).join
  end

  def assert_round_trip(before, after, **options)
    diff = StringCraft::Diff.new(before, after, **options)
    assert_equal before, rebuild(diff, :insert)
    assert_equal after, rebuild(diff, :delete)
    diff
  end

  def test_explains_a_small_change
    diff = assert_round_trip('colour', 'color')
    assert_equal [[:keep, 'colo'], [:delete, 'u'], [:keep, 'r']], diff.edits.map { |e| [e.kind, e.text] }
    assert_equal '1 character removed.', diff.summary
    assert_equal 4, diff.edits[1].old_position
  end

  def test_identical_and_empty_texts
    assert_equal 'No differences.', StringCraft::Diff.new('', '').summary
    assert StringCraft::Diff.new('same', 'same').identical?
    assert_round_trip('', 'new')
    assert_round_trip('old', '')
  end

  def test_never_splits_grapheme_clusters
    family = "\u{1F468}‍\u{1F469}‍\u{1F467}"
    diff = assert_round_trip("a#{family}b", "a\u{1F468}b")
    assert_includes diff.edits.map(&:text), family
    accent = assert_round_trip("café", 'cafe')
    assert_equal "é", accent.edits.find { |e| e.kind == :delete }.text
  end

  def test_handles_right_to_left_text
    assert_round_trip("שלום", "שלום עולם")
  end

  def test_long_texts_compare_by_line
    before = (1..800).map { |i| "line #{i}\n" }.join
    diff = assert_round_trip(before, before.sub("line 400\n", "changed\n"))
    assert_equal 'line', diff.unit
    assert_equal '1 line added, 1 line removed.', diff.summary
  end

  def test_falls_back_when_the_edit_cap_is_reached
    diff = assert_round_trip("abc\n", "xyz\n", max_d: 2)
    assert_equal 'line', diff.unit
    replaced = assert_round_trip("a\nb\n", "c\nd\n", max_d: 1)
    assert_match(/replacing/, replaced.note)
  end

  def test_refuses_oversize_input
    assert_raises(StringCraft::DiffTooLarge) { StringCraft::Diff.new('x' * 100_001, '') }
  end

  def test_finds_the_shortest_script
    random = Random.new(7)
    300.times do
      a = Array.new(random.rand(12)) { %w(a b c)[random.rand(3)] }.join
      b = Array.new(random.rand(12)) { %w(a b c)[random.rand(3)] }.join
      diff = assert_round_trip(a, b)
      changed = diff.edits.reject { |e| e.kind == :keep }.inject(0) { |sum, e| sum + e.length }
      assert_equal a.length + b.length - 2 * lcs(a, b), changed, "#{a} -> #{b}"
    end
  end

  private

  def lcs(a, b)
    row = Array.new(b.length + 1, 0)
    a.each_char do |x|
      previous = 0
      b.each_char.with_index(1) do |y, j|
        current = row[j]
        row[j] = x == y ? previous + 1 : [row[j], row[j - 1]].max
        previous = current
      end
    end
    row[b.length]
  end
end
