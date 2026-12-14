class CreateExamAnswers < ActiveRecord::Migration[8.1]
  def change
    # 模試・診断で選んだ答え(足すだけ。最後に選んだものが答え)。提出したときに Attempt を作る(docs/adr/0011)
    create_table :exam_answers do |t|
      t.references :study_session, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.string :chosen, null: false
      t.datetime :answered_at, null: false
      t.timestamps
    end
  end
end
