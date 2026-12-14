# 暗記カード(表と裏)。教材パックから取り込む。
class Card < ApplicationRecord
  has_many :card_reviews, dependent: :restrict_with_exception
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position) }
end
