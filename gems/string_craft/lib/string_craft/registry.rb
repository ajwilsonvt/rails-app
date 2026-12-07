module StringCraft
  # Looks operations up by name. The registry is the single list of what a
  # pipeline may contain, so stored or user-supplied steps can only ever name
  # operations defined here.
  class Registry
    def initialize(operations)
      @operations = {}
      operations.each do |operation|
        raise ArgumentError, "duplicate operation #{operation.name}" if @operations.key?(operation.name)
        @operations[operation.name] = operation
      end
      @operations.freeze
      freeze
    end

    def fetch(name)
      @operations.fetch(name.to_s) { raise UnknownOperation, "unknown operation #{name.to_s.inspect}" }
    end

    def names
      @operations.keys
    end

    def each(&block)
      @operations.each_value(&block)
    end

    def self.default
      @default ||= new(Operations::ALL)
    end
  end
end
