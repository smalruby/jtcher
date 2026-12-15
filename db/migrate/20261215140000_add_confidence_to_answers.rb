# 答えるときの自信(ある / ない / わからない)。得意・不得意の判定に使う(docs/adr/0014)
class AddConfidenceToAnswers < ActiveRecord::Migration[8.1]
  def change
    add_column :attempts, :confidence, :string
    add_column :exam_answers, :confidence, :string
  end
end
