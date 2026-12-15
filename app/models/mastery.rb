# 章ごとの得意度(docs/adr/0014)。
# 得意かどうかは「自信があって正解した」割合で決める(自信だけ、正解だけでは決めない)。
# はじめの見込み PRIOR に PRIOR_WEIGHT 問ぶん寄せ、古い答えほど軽く数える(半減期 HALF_LIFE)。
# 判定期間: どの章も needed 問(章の問題数の 6%、3〜5 問)を解くまで。朝の問題の中で行い、準備の時間は増やさない。
class Mastery
  PRIOR = 0.5
  PRIOR_WEIGHT = 2.0
  HALF_LIFE = 14.days
  STRONG = 0.65
  DIAGNOSE_RATE = 0.06
  DIAGNOSE_RANGE = 3..5

  Entry = Data.define(:chapter, :answered, :needed, :score) do
    def number = chapter.number
    def diagnosed? = answered >= needed
    def strong? = score >= STRONG
    def deficit = [needed - answered, 0].max
  end

  def initialize(user, now: Time.current)
    @user = user
    @now = now
  end

  def entries
    @entries ||= begin
      sizes = Question.active.where(source: "book").group(:chapter_number).count
      by_chapter = attempts.group_by { it.question.chapter_number }
      Chapter.order(:number).select { sizes[it.number].to_i.positive? }.map do |c|
        list = by_chapter.fetch(c.number, [])
        Entry.new(chapter: c, answered: list.map(&:question_id).uniq.size,
          needed: [(sizes[c.number] * DIAGNOSE_RATE).ceil.clamp(DIAGNOSE_RANGE), sizes[c.number]].min, score: score(list))
      end
    end
  end

  def [](number) = entries.find { it.number == number }
  def diagnosing? = entries.any? { !it.diagnosed? }
  def remaining_diagnosis = entries.sum(&:deficit)

  private

  def score(list)
    weights = list.map { 0.5**((@now - it.answered_at) / HALF_LIFE) }
    hits = list.zip(weights).sum { |a, w| (a.confident? && a.correct?) ? w : 0 }
    (hits + PRIOR * PRIOR_WEIGHT) / (weights.sum + PRIOR_WEIGHT)
  end

  def attempts
    Attempt.joins(:study_session).merge(@user.study_sessions.counted).includes(:question).to_a
  end
end
