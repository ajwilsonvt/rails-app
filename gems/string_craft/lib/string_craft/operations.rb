module StringCraft
  # The built-in operations. Every one is grapheme-aware where it matters, so
  # combining marks and multi-codepoint emoji are never split.
  module Operations
    GRAPHEME = /\X/

    def self.graphemes(text)
      text.scan(GRAPHEME)
    end

    def self.titlecase(text)
      text.split(/(\s+)/).map { |part| part =~ /\A\s+\z/ ? part : part.capitalize }.join
    end

    def self.truncate(text, limit)
      clusters = graphemes(text)
      return text if clusters.length <= limit
      return '' if limit.zero?
      clusters.first(limit - 1).join.rstrip + "…"
    end

    ALL = [
      Operation.new(:append, 'Append', :text) { |text, suffix| text + suffix },
      Operation.new(:prepend, 'Prepend', :text) { |text, prefix| prefix + text },
      Operation.new(:trim, 'Trim edges', :none) { |text, _| text.strip },
      Operation.new(:squeeze, 'Collapse spaces', :none) { |text, _| text.gsub(/[[:space:]]+/, ' ') },
      Operation.new(:upcase, 'UPPERCASE', :none) { |text, _| text.upcase },
      Operation.new(:downcase, 'lowercase', :none) { |text, _| text.downcase },
      Operation.new(:titlecase, 'Title Case', :none) { |text, _| titlecase(text) },
      Operation.new(:reverse, 'Reverse', :none) { |text, _| graphemes(text).reverse.join },
      Operation.new(:truncate, 'Truncate to length', :count) { |text, limit| truncate(text, limit) }
    ].freeze
  end
end
