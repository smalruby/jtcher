class CreateEssayDrafts < ActiveRecord::Migration[8.1]
  def change
    # 論述の答案(足すだけ。保存するたびに行を足し、問ごとに最後の行がいまの答案)。答案は本人が書く(AI は書かない)
    create_table :essay_drafts do |t|
      t.references :study_session, null: false, foreign_key: true
      t.integer :number, null: false   # 何問目か(1, 2)
      t.string :theme, null: false, default: ""
      t.text :body, null: false, default: ""
      t.datetime :saved_at, null: false
      t.timestamps
    end
  end
end
