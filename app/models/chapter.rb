# 問題集の章
class Chapter < ApplicationRecord
  scope :ordered, -> { order(:number) }
  has_many :questions, primary_key: :number, foreign_key: :chapter_number, inverse_of: false
end
