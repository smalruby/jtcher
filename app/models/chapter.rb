# 問題集の章
class Chapter < ApplicationRecord
  FIELDS = {"teaching" => "教職", "info" => "情報"}.freeze

  scope :ordered, -> { order(:number) }

  def info? = field == "info"
  has_many :questions, primary_key: :number, foreign_key: :chapter_number, inverse_of: false
end
