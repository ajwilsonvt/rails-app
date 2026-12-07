module StringCraft
  # Describes one kind of transformation: its stable name, a human label, and
  # whether it takes an argument. The transformation itself is a callable that
  # receives the text and the (already validated) argument.
  class Operation
    ARGUMENT_KINDS = [:none, :text, :count].freeze
    MAX_TEXT_ARGUMENT = 50
    MAX_COUNT_ARGUMENT = 10_000

    attr_reader :name, :label, :argument_kind

    def initialize(name, label, argument_kind, &transform)
      unless ARGUMENT_KINDS.include?(argument_kind)
        raise ArgumentError, "unknown argument kind #{argument_kind.inspect}"
      end
      @name = name.to_s.freeze
      @label = label.freeze
      @argument_kind = argument_kind
      @transform = transform
      freeze
    end

    def takes_argument?
      argument_kind != :none
    end

    # Returns the argument in canonical form, or raises InvalidArgument.
    def normalize_argument(argument)
      case argument_kind
      when :none
        raise InvalidArgument, "#{label} takes no argument" unless blank?(argument)
        nil
      when :text
        text = argument.to_s
        raise InvalidArgument, "#{label} needs some text" if text.empty?
        if text.length > MAX_TEXT_ARGUMENT
          raise InvalidArgument, "#{label} text is limited to #{MAX_TEXT_ARGUMENT} characters"
        end
        text
      when :count
        count = Integer(argument.to_s, 10) rescue nil
        unless count && count >= 0 && count <= MAX_COUNT_ARGUMENT
          raise InvalidArgument, "#{label} needs a whole number from 0 to #{MAX_COUNT_ARGUMENT}"
        end
        count
      end
    end

    def apply(text, argument)
      @transform.call(text, argument)
    end

    private

    def blank?(value)
      value.nil? || value.to_s.empty?
    end
  end
end
