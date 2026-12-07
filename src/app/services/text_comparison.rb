# Side-by-side measurements of two texts. Lengths are reported in graphemes
# (what a reader counts), code points, and UTF-8 bytes, which differ for
# accented letters and emoji.
class TextComparison
  Measure = Struct.new(:label, :left, :right)

  attr_reader :left, :right

  def initialize(left, right)
    @left = left.to_s
    @right = right.to_s
  end

  def identical?
    left == right
  end

  def measures
    [
      Measure.new('Characters (graphemes)', graphemes(left).length, graphemes(right).length),
      Measure.new('Code points', left.length, right.length),
      Measure.new('UTF-8 bytes', left.bytesize, right.bytesize),
      Measure.new('Words', words(left), words(right)),
      Measure.new('Lines', lines(left), lines(right))
    ]
  end

  def common_prefix_length
    shared_run(graphemes(left), graphemes(right))
  end

  def common_suffix_length
    shared_run(graphemes(left).reverse, graphemes(right).reverse)
  end

  private

  def graphemes(text)
    text.scan(/\X/)
  end

  def words(text)
    text.scan(/[[:word:]]+/).length
  end

  def lines(text)
    text.empty? ? 0 : text.count("\n") + (text.end_with?("\n") ? 0 : 1)
  end

  def shared_run(a, b)
    count = 0
    count += 1 while count < a.length && count < b.length && a[count] == b[count]
    count
  end
end
