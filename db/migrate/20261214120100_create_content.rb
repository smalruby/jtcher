# 教材(教材パックから取り込む。取り込むたびに key で上書きする。docs/adr/0002)
class CreateContent < ActiveRecord::Migration[8.1]
  def change
    create_table :content_packs do |t|
      t.string :version, null: false
      t.string :sha256, null: false
      t.json :counts, null: false, default: {}
      t.datetime :imported_at, null: false
      t.timestamps
    end

    create_table :slots do |t|
      t.integer :number, null: false
      t.string :name, null: false
      t.json :chapter_numbers, null: false, default: []
      t.float :prior, null: false, default: 0.5
      t.timestamps
    end
    add_index :slots, :number, unique: true

    create_table :chapters do |t|
      t.integer :number, null: false
      t.string :name, null: false
      t.json :slot_numbers, null: false, default: []
      t.timestamps
    end
    add_index :chapters, :number, unique: true

    create_table :questions do |t|
      t.string :key, null: false
      t.string :source, null: false
      t.integer :chapter_number
      t.json :slot_numbers, null: false, default: []
      t.integer :position, null: false
      t.text :stem, null: false
      t.json :choices, null: false, default: {}
      t.string :answer, null: false
      t.text :explanation
      t.json :tags, null: false, default: []
      t.boolean :active, null: false, default: true
      t.string :content_version, null: false
      t.timestamps
    end
    add_index :questions, :key, unique: true
    add_index :questions, [:source, :position]

    create_table :cards do |t|
      t.string :key, null: false
      t.integer :chapter_number
      t.integer :slot_number
      t.integer :position, null: false
      t.text :front, null: false
      t.text :back, null: false
      t.json :question_keys, null: false, default: []
      t.boolean :active, null: false, default: true
      t.string :content_version, null: false
      t.timestamps
    end
    add_index :cards, :key, unique: true

    create_table :notes do |t|
      t.string :key, null: false
      t.string :title, null: false
      t.integer :chapter_number
      t.text :body, null: false
      t.boolean :active, null: false, default: true
      t.string :content_version, null: false
      t.timestamps
    end
    add_index :notes, :key, unique: true
  end
end
