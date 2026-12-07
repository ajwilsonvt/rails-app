module StringCraft
  # Myers' O(ND) shortest edit script over two token lists, where D is the number
  # of insertions plus deletions. Work and memory are bounded by max_d.
  module Myers
    # Returns [[:keep|:delete|:insert, token], ...], or nil if D would exceed max_d.
    def self.diff(a, b, max_d)
      limit = [a.length + b.length, max_d].min
      frontier = { 1 => 0 }
      trace = []
      (0..limit).each do |d|
        trace << frontier.dup
        (-d).step(d, 2) do |k|
          x = down?(frontier, k, d) ? frontier[k + 1] : frontier[k - 1] + 1
          y = x - k
          while x < a.length && y < b.length && a[x] == b[y]
            x += 1
            y += 1
          end
          frontier[k] = x
          return backtrack(a, b, trace) if x >= a.length && y >= b.length
        end
      end
      nil
    end

    # Whether the furthest path on diagonal k arrives by an insertion.
    def self.down?(frontier, k, d)
      k == -d || (k != d && frontier[k - 1] < frontier[k + 1])
    end

    def self.backtrack(a, b, trace)
      x = a.length
      y = b.length
      edits = []
      (trace.length - 1).downto(1) do |d|
        frontier = trace[d]
        k = x - y
        down = down?(frontier, k, d)
        previous_k = down ? k + 1 : k - 1
        previous_x = frontier[previous_k]
        previous_y = previous_x - previous_k
        while x > previous_x && y > previous_y
          edits << [:keep, a[x - 1]]
          x -= 1
          y -= 1
        end
        if down && x == previous_x
          edits << [:insert, b[y - 1]]
          y -= 1
        else
          edits << [:delete, a[x - 1]]
          x -= 1
        end
      end
      while x > 0 && y > 0
        edits << [:keep, a[x - 1]]
        x -= 1
        y -= 1
      end
      edits.reverse!
    end
    private_class_method :down?, :backtrack
  end
end
