# 教材パック(問題・暗記カード・ノート)を取り込んだ記録。教材そのものはリポジトリに入れない(docs/adr/0002)。
# 取り込みは ContentPack::Import。
class ContentPack < ApplicationRecord
  validates :version, :sha256, :imported_at, presence: true

  def self.current = order(:imported_at, :id).last
end
