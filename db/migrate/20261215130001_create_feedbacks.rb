# AI への要望(書き足すだけ。反映したかどうかは持たない)
class CreateFeedbacks < ActiveRecord::Migration[8.1]
  def change
    create_table :feedbacks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :category, null: false
      t.json :answers, null: false, default: {}
      t.json :timeline, null: false, default: []
      t.references :question, foreign_key: true
      t.string :reproducibility
      t.string :version
      t.datetime :created_at, null: false
    end
  end
end
