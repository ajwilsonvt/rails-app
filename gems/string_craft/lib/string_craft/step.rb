module StringCraft
  # One configured use of an operation, e.g. "append ' world'". Immutable.
  class Step
    attr_reader :operation, :argument

    def initialize(operation, argument = nil)
      @operation = operation
      @argument = operation.normalize_argument(argument)
      freeze
    end

    def name
      operation.name
    end

    def apply(text)
      operation.apply(text, argument)
    end

    def description
      argument.nil? ? operation.label : "#{operation.label} #{argument.inspect}"
    end

    def to_h
      argument.nil? ? { 'op' => name } : { 'op' => name, 'arg' => argument }
    end

    def ==(other)
      other.is_a?(Step) && other.name == name && other.argument == argument
    end
    alias eql? ==

    def hash
      [name, argument].hash
    end
  end
end
