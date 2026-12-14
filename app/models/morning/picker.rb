module Morning
  # 朝の問題を選ぶ。復習(間違えた・あやしい問題で、解いてから REVIEW_AFTER 日たったもの)を先に、
  # そのあと問題集の順で、まだ解いていない問題。
  class Picker
    REVIEW_AFTER = [3.days, 10.days].freeze
    DEFAULT_COUNT = 9
    MAX_REVIEWS = 3

    def initialize(user, now: Time.current)
      @user = user
      @now = now
    end

    def pick(count: DEFAULT_COUNT)
      reviews = due_reviews.first(MAX_REVIEWS)
      fresh = Course.new(@user.course).order(unanswered.where.not(id: reviews.map(&:id)).to_a).first(count - reviews.size)
      reviews + fresh
    end

    def due_reviews
      latest = attempts.group_by(&:question_id).transform_values { it.max_by(&:answered_at) }
      counts = attempts.group_by(&:question_id).transform_values(&:size)
      due_ids = latest.select do |qid, a|
        wait = REVIEW_AFTER[[counts[qid] - 1, REVIEW_AFTER.size - 1].min]
        a.needs_review? && a.answered_at <= @now - wait
      end.keys
      Question.active.where(id: due_ids).ordered.to_a
    end

    def unanswered = Question.active.where(source: "book").where.not(id: attempts.map(&:question_id)).ordered

    private

    def attempts = @attempts ||= Attempt.joins(:study_session).merge(@user.study_sessions.counted).to_a
  end
end
