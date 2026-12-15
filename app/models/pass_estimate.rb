# 合格率の計算結果(PassMeter)を残したもの。1 日 1 回と、模試・診断を提出したときに足す。推移のグラフに使う。
class PassEstimate < ApplicationRecord
  belongs_to :user

  scope :chronological, -> { order(:computed_at) }

  def self.record!(user, meter: PassMeter.new(user), now: Time.current)
    user.pass_estimates.create!(computed_at: now, probability: meter.probability, expected_score: meter.expected_score,
      by_slot: meter.slots.to_h { [it.slot.number, it.probability.round(3)] })
  end

  # 今日の分がまだなら残す
  def self.record_daily!(user, meter: PassMeter.new(user), now: Time.current)
    user.pass_estimates.where(computed_at: StudyDay.range(StudyDay.today(now))).exists? || record!(user, meter:, now:)
  end
end
