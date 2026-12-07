module StringCraft
  # An ordered list of steps plus an undo cursor.
  #
  # Steps before the cursor are active; steps after it are the redo history.
  # Adding a step discards the redo history, exactly like an editor. Every
  # method returns a new Pipeline, so a pipeline can be shared, stored, or
  # rebuilt from a form without any hidden mutable state.
  class Pipeline
    MAX_STEPS = 20
    FORMAT_VERSION = 1

    # The result of running a pipeline: the input, each active step with the
    # text it produced, and the final output.
    Preview = Struct.new(:input, :stages, :output)
    Stage = Struct.new(:step, :output)

    attr_reader :steps, :cursor

    def initialize(steps = [], cursor = nil, registry = Registry.default)
      @steps = steps.dup.freeze
      @cursor = cursor.nil? ? @steps.length : cursor
      @registry = registry
      raise InvalidPipeline, "cursor #{@cursor} is outside 0..#{@steps.length}" unless (0..@steps.length).cover?(@cursor)
      raise InvalidPipeline, "a pipeline holds at most #{MAX_STEPS} steps" if @steps.length > MAX_STEPS
      freeze
    end

    def active_steps
      steps.first(cursor)
    end

    def add(name, argument = nil)
      step = Step.new(@registry.fetch(name), argument)
      rebuild(active_steps + [step], cursor + 1)
    end

    def undo
      raise InvalidPipeline, 'nothing to undo' unless can_undo?
      rebuild(steps, cursor - 1)
    end

    def redo
      raise InvalidPipeline, 'nothing to redo' unless can_redo?
      rebuild(steps, cursor + 1)
    end

    def can_undo?
      cursor > 0
    end

    def can_redo?
      cursor < steps.length
    end

    def empty?
      active_steps.empty?
    end

    # Runs the active steps, recording the text after each one.
    def preview(input)
      text = input.to_s
      stages = active_steps.map do |step|
        text = step.apply(text)
        Stage.new(step, text)
      end
      Preview.new(input.to_s, stages, text)
    end

    def call(input)
      preview(input).output
    end

    # Plain data for storage: { 'version' => 1, 'cursor' => n, 'steps' => [...] }.
    def to_h
      { 'version' => FORMAT_VERSION, 'cursor' => cursor, 'steps' => steps.map(&:to_h) }
    end

    # Rebuilds a pipeline from untrusted data, validating every field.
    def self.from_h(data, registry = Registry.default)
      raise InvalidPipeline, 'pipeline data must be a hash' unless data.is_a?(Hash)
      data = stringify(data)
      unless data['version'] == FORMAT_VERSION
        raise InvalidPipeline, "unsupported pipeline format #{data['version'].inspect}"
      end
      raw_steps = data['steps']
      raise InvalidPipeline, 'steps must be a list' unless raw_steps.is_a?(Array)
      raise InvalidPipeline, "a pipeline holds at most #{MAX_STEPS} steps" if raw_steps.length > MAX_STEPS
      steps = raw_steps.map do |raw|
        raise InvalidPipeline, 'each step must be a hash' unless raw.is_a?(Hash)
        raw = stringify(raw)
        Step.new(registry.fetch(raw['op']), raw['arg'])
      end
      cursor = data.key?('cursor') ? data['cursor'] : steps.length
      raise InvalidPipeline, 'cursor must be an integer' unless cursor.is_a?(Integer)
      new(steps, cursor, registry)
    end

    def ==(other)
      other.is_a?(Pipeline) && other.steps == steps && other.cursor == cursor
    end

    private

    def rebuild(new_steps, new_cursor)
      self.class.new(new_steps, new_cursor, @registry)
    end

    def self.stringify(hash)
      result = {}
      hash.each { |key, value| result[key.to_s] = value }
      result
    end
    private_class_method :stringify
  end
end
