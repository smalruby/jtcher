# 画面を開いた記録(AI への要望に「直近の流れ」を付けるため)。7 日で消す
class CreatePageVisits < ActiveRecord::Migration[8.1]
  def change
    create_table :page_visits do |t| # rubocop:disable Rails/CreateTableWithTimestamps -- 時刻は visited_at だけ
      t.references :user, null: false, foreign_key: true
      t.string :path, null: false
      t.string :frame
      t.datetime :visited_at, null: false
    end
    add_index :page_visits, [:user_id, :visited_at]
    add_index :page_visits, :visited_at
  end
end
