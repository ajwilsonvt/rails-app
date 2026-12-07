module StringCraft
  # Base class for every error the gem raises, so callers can rescue one type.
  class Error < StandardError; end

  # A step names an operation the registry does not know.
  class UnknownOperation < Error; end

  # A step's argument is missing, unexpected, or out of bounds.
  class InvalidArgument < Error; end

  # Serialized pipeline data is malformed or exceeds the limits.
  class InvalidPipeline < Error; end

  # A text is too large to compare.
  class DiffTooLarge < Error; end
end
