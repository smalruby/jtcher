# レベル(docs/adr/0012)。ドラゴンクエストのように、レベルが上がるほど次のレベルまでに要るポイントが増える。
# レベル N-1 から N に上げるのに要るポイント: 12 + 5 × (N - 2)^0.8
#   参考にした式(12 + 5 × (N - 2)^2.6)の指数だけを変えた。2.6 だと LV100 に数百万ポイント要り、計画をこなしても届かない。
#   0.8 にすると、計画(2026-12 〜 2027-05)を全部こなして約 12,000 ポイントで LV100、
#   その 4 割(約 4,900 ポイント、2 月中ごろ。問題集を 1 周して復習が回り始めたころ)で LV60(合格圏内)になる。
class Level
  MAX = 100
  PASS_ZONE = 60

  # レベル N になるまでの合計ポイント(LV1 は 0)
  THRESHOLDS = (2..MAX).each_with_object([0, 0]) { |n, acc| acc << acc.last + (12 + 5 * (n - 2)**0.8).round }.freeze

  def self.need(n) = THRESHOLDS[n] - THRESHOLDS[n - 1]
  def self.at(points) = (1..MAX).to_a.rfind { THRESHOLDS[it] <= points }

  attr_reader :points, :number

  def initialize(points)
    @points = points
    @number = self.class.at(points)
  end

  def max? = number == MAX
  def pass_zone? = number >= PASS_ZONE
  def to_next = max? ? 0 : THRESHOLDS[number + 1] - points
  # いまのレベルの中で、どこまで来たか(0.0〜1.0)
  def progress = max? ? 1.0 : (points - THRESHOLDS[number]).fdiv(self.class.need(number + 1))
end
