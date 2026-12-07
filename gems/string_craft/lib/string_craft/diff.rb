module StringCraft
  # Compares two texts and explains the difference as an edit script.
  #
  # Short texts are compared by grapheme cluster, long ones by line. When two
  # texts differ by more than max_d edits the engine does not keep searching: it
  # moves to lines, and past that reports a whole replacement, and says so.
  class Diff
    MAX_LENGTH = 100_000
    MAX_GRAPHEMES = 2_000
    MAX_D = 1_000

    # A run of one kind. Positions are 0-based token offsets in each text.
    Edit = Struct.new(:kind, :text, :old_position, :new_position, :length)

    attr_reader :edits, :unit, :note

    def initialize(before, after, max_d: MAX_D)
      before = before.to_s
      after = after.to_s
      if before.length > MAX_LENGTH || after.length > MAX_LENGTH
        raise DiffTooLarge, "texts over #{MAX_LENGTH} characters cannot be compared"
      end
      @note = nil
      script = by_grapheme(before, after, max_d) || by_line(before, after, max_d)
      @edits = coalesce(script).freeze
    end

    def identical?
      edits.all? { |edit| edit.kind == :keep }
    end

    def summary
      return 'No differences.' if identical?
      parts = [[:insert, 'added'], [:delete, 'removed']].map do |kind, verb|
        count = edits.select { |edit| edit.kind == kind }.inject(0) { |sum, edit| sum + edit.length }
        "#{count} #{unit}#{'s' unless count == 1} #{verb}" if count > 0
      end
      "#{parts.compact.join(', ')}."
    end

    private

    def by_grapheme(before, after, max_d)
      a = Operations.graphemes(before)
      b = Operations.graphemes(after)
      return nil if a.length > MAX_GRAPHEMES || b.length > MAX_GRAPHEMES
      @unit = 'character'
      script = Myers.diff(a, b, max_d)
      @note = 'The texts differ too much to compare by character, so whole lines are shown.' unless script
      script
    end

    def by_line(before, after, max_d)
      @unit = 'line'
      a = before.lines
      b = after.lines
      Myers.diff(a, b, max_d) || replacement(a, b)
    end

    def replacement(a, b)
      @note = 'The texts differ too much to align, so one is shown replacing the other.'
      a.map { |line| [:delete, line] } + b.map { |line| [:insert, line] }
    end

    def coalesce(script)
      old_position = 0
      new_position = 0
      script.chunk_while { |left, right| left[0] == right[0] }.map do |run|
        kind = run[0][0]
        edit = Edit.new(kind, run.map { |pair| pair[1] }.join, old_position, new_position, run.length)
        old_position += run.length unless kind == :insert
        new_position += run.length unless kind == :delete
        edit
      end
    end
  end
end
