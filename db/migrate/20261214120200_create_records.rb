# 学習の記録(足すだけ。書き換えない。docs/adr/0002)
class CreateRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :study_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false
      t.json :question_keys, null: false, default: []
      t.integer :time_limit_minutes
      t.datetime :started_at, null: false
      t.timestamps
    end

    create_table :study_session_ends do |t|
      t.references :study_session, null: false, foreign_key: true, index: {unique: true}
      t.datetime :ended_at, null: false
      t.timestamps
    end

    create_table :attempts do |t|
      t.references :study_session, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.string :chosen, null: false
      t.boolean :correct, null: false
      t.boolean :unsure, null: false, default: false
      t.integer :seconds
      t.string :content_version, null: false
      t.datetime :answered_at, null: false
      t.timestamps
    end
    add_index :attempts, [:question_id, :answered_at]
    add_index :attempts, [:question_id, :study_session_id], unique: true

    create_table :card_reviews do |t|
      t.references :study_session, null: false, foreign_key: true
      t.references :card, null: false, foreign_key: true
      t.string :result, null: false
      t.datetime :reviewed_at, null: false
      t.timestamps
    end
    add_index :card_reviews, [:card_id, :reviewed_at]

    create_table :card_review_cancellations do |t|
      t.references :card_review, null: false, foreign_key: true, index: {unique: true}
      t.datetime :cancelled_at, null: false
      t.timestamps
    end

    create_table :pass_estimates do |t|
      t.datetime :computed_at, null: false
      t.float :probability, null: false
      t.float :expected_score, null: false
      t.json :by_slot, null: false, default: {}
      t.timestamps
    end
  end
end
