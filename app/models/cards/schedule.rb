module Cards
  # 暗記カードの出番(Leitner 方式、docs/adr/0006)。箱 1〜5 で、次に出すまでの日数が決まる。
  # 「覚えた」で 1 つ上の箱へ、「まだ」で箱 1 へ。1 回の勉強の中で同じカードを何度か押しても、数えるのは最初の 1 回だけ。
  # 箱と出番は、取り消していない記録(CardReview.effective)から毎回計算する。
  class Schedule
    INTERVALS = {1 => 1.day, 2 => 3.days, 3 => 7.days, 4 => 14.days, 5 => 30.days}.freeze
    NEW_PER_DAY = 20

    State = Data.define(:card, :box, :due_at) do
      def new? = box.zero?
    end

    def initialize(user, now: Time.current)
      @user = user
      @now = now
    end

    def states
      @states ||= begin
        firsts = reviews.group_by { [it.card_id, it.study_session_id] }.values.map { it.min_by { [it.reviewed_at, it.id] } }
        by_card = firsts.group_by(&:card_id)
        Card.active.ordered.map do |card|
          box = 0
          last = nil
          by_card.fetch(card.id, []).sort_by(&:reviewed_at).each do |r|
            box = (r.result == "remembered") ? [box + 1, 5].min : 1
            last = r.reviewed_at
          end
          State.new(card:, box:, due_at: last && (last + INTERVALS.fetch(box)).beginning_of_day)
        end
      end
    end

    # 今日の出番: 出番が来たカード(早く来た順)と、新しいカード(1 日 NEW_PER_DAY 枚まで。今日始めた分を引く)
    def deck
      due = states.reject(&:new?).select { it.due_at <= @now }.sort_by(&:due_at).map(&:card)
      # 章ごとにまとめて出す(ChapterOrder)
      ChapterOrder.group(due + states.select(&:new?).first(new_today_left).map(&:card))
    end

    def due_count = states.count { !it.new? && it.due_at <= @now }
    def new_today_left = [NEW_PER_DAY - started_today, 0].max
    def box_counts = states.group_by(&:box).transform_values(&:size)

    private

    def reviews
      CardReview.effective.joins(:study_session).merge(@user.study_sessions.card_counted).to_a
    end

    def started_today
      first_ever = reviews.group_by(&:card_id).transform_values { it.map(&:reviewed_at).min }
      first_ever.values.count { it >= @now.beginning_of_day }
    end
  end
end
