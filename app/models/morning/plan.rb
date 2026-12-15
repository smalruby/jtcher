module Morning
  # 「バランス」の新しい問題の選び方(docs/adr/0014)。
  # 判定期間: 足りない章から、章ごとにまとめて出す。
  # 判定のあと: その日に覚える数(間違えそうな数の見込み)が TO_LEARN ほどになるように、得意な章と不得意な章を混ぜる。
  #   得意な章が多く残るうちは得意が中心(1 段目)。減るにつれて不得意が増える(2 段目・3 段目)。不得意な章も毎日 1 問は混ぜる。
  #   どちらも、得意度の高い章から(不得意な章でも、ほぼ分かる章から)。
  class Plan
    TO_LEARN = 3

    def initialize(mastery, pool)
      @mastery = mastery
      # 章 => まだ解いていない問題(問題集の順)
      @pool = pool.group_by(&:chapter_number).transform_values { it.sort_by(&:position) }
    end

    def pick(count)
      return [] if count <= 0
      @mastery.diagnosing? ? diagnose(count) : mix(count)
    end

    # 0: 判定中、1〜3: 段
    def stage(count = Picker::DEFAULT_COUNT)
      return 0 if @mastery.diagnosing?
      share = weak_count(count).fdiv(count)
      return 1 if share <= 1.0 / 3
      (share <= 2.0 / 3) ? 2 : 3
    end

    private

    def diagnose(count)
      needy = @mastery.entries.reject(&:diagnosed?).select { @pool[it.number]&.any? }
      needy = Course.new("balanced").order(needy.map { @pool[it.number].first }).map { @mastery[it.chapter_number] }
      picked = take(needy.to_h { [it.number, it.deficit] }, count)
      picked + take_from(strong + weak, count - picked.size, exclude: picked)
    end

    def mix(count)
      n = weak_count(count)
      w = take_from(weak, n)
      s = take_from(strong, count - w.size)
      w += take_from(weak, count - w.size - s.size, exclude: w)
      s + w
    end

    def weak_count(count)
      return 0 if weak.empty?
      return count if strong.empty?
      s = strong.first.score
      w = weak.first.score
      ((TO_LEARN - count * (1 - s)) / (s - w)).round.clamp(1, count)
    end

    def available = @mastery.entries.select { @pool[it.number]&.any? }.sort_by { -it.score }
    def strong = available.select(&:strong?)
    def weak = available.reject(&:strong?)

    # 章の順に、章ごとにまとめて取る
    def take_from(entries, n, exclude: [])
      take(entries.to_h { [it.number, Float::INFINITY] }, n, exclude:)
    end

    def take(limits, n, exclude: [])
      out = []
      limits.each do |number, limit|
        break if out.size >= n
        rest = @pool.fetch(number, []) - exclude
        out.concat(rest.first([limit, n - out.size].min))
      end
      out
    end
  end
end
