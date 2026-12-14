# 補完ノート・図解(Markdown)。教材パックから取り込む。
class Note < ApplicationRecord
  scope :active, -> { where(active: true) }
end
