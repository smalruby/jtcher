# 本番の 20 問の枠(問1〜問20)。prior は記録がないときの正答の見込み(合格率の計算のはじめの値)。
class Slot < ApplicationRecord
  scope :ordered, -> { order(:number) }
end
