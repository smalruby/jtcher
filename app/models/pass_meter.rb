# 合格率メーター(app-design 6.4)。
# 1. 20 の枠ごとに正答の見込みを出す。その枠の問題の記録を使い、新しい記録ほど重く数える(半分になるまで 14 日)。
#    記録が少ない枠は、はじめの見込み(Slot#prior)に寄せる(PRIOR_WEIGHT 回ぶんの記録があるとみなす)。
# 2. 20 問それぞれの見込みから、正解数の分布を順に足し込んで出す(ポアソン二項分布)。
# 3. PASS_LINE 問以上の確率を合格率、平均の正解数を見込みの点とする。目標は TARGET 問。
# 今日の復習(kind: review)は数えない(docs/adr/0009)。
class PassMeter
  HALF_LIFE_DAYS = 14.0
  PRIOR_WEIGHT = 3.0
  PASS_LINE = 12
  TARGET = 16

  SlotEstimate = Data.define(:slot, :probability, :attempts, :correct) do
    def level
      if probability < 0.6 then :weak
      elsif probability < 0.8 then :fair
      else :good
      end
    end
  end

  def initialize(user, now: Time.current)
    @user = user
    @now = now
  end

  def slots
    @slots ||= begin
      by_slot = Hash.new { |h, k| h[k] = [] }
      attempts.each { |a| a.question.slot_numbers.each { by_slot[it] << a } }
      Slot.ordered.map do |slot|
        list = by_slot[slot.number]
        weights = list.map { 0.5**((@now - it.answered_at) / 1.day / HALF_LIFE_DAYS) }
        hit = list.zip(weights).sum { |a, w| a.correct? ? w : 0 }
        p = (PRIOR_WEIGHT * slot.prior + hit) / (PRIOR_WEIGHT + weights.sum)
        SlotEstimate.new(slot:, probability: p, attempts: list.size, correct: list.count(&:correct?))
      end
    end
  end

  def expected_score = slots.sum(&:probability)

  # 正解数ごとの確率(0〜20 問)
  def distribution
    slots.reduce([1.0]) do |dist, s|
      (0..dist.size).map { |k| (dist[k] || 0) * (1 - s.probability) + (k.positive? ? dist[k - 1] * s.probability : 0) }
    end
  end

  def probability(at_least: PASS_LINE) = distribution.drop(at_least).sum
  def weakest(n = 5) = slots.sort_by(&:probability).first(n)

  private

  def attempts
    @attempts ||= Attempt.joins(:study_session).merge(@user.study_sessions.counted).includes(:question).to_a
  end
end
