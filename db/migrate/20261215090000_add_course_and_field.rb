class AddCourseAndField < ActiveRecord::Migration[8.1]
  def change
    # 出題の順番(設定)。sequential: 第1章から順に / info_first: 情報の章を先に / balanced: 情報と教職を交互に
    add_column :users, :course, :string, null: false, default: "balanced"
    # 章の分野。teaching: 教職に関する科目 / info: 教科(情報)に関する科目
    add_column :chapters, :field, :string, null: false, default: "teaching"
  end
end
