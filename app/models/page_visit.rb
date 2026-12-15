# 画面を開いた記録。AI への要望の「直近の流れ」に使う。KEEP をすぎたら消す(config/recurring.yml)
class PageVisit < ApplicationRecord
  KEEP = 7.days

  belongs_to :user

  scope :expired, -> { where(visited_at: ...KEEP.ago) }

  def self.prune! = expired.delete_all
end
