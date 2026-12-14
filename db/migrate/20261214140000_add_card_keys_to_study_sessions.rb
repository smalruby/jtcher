class AddCardKeysToStudySessions < ActiveRecord::Migration[8.1]
  def change
    add_column :study_sessions, :card_keys, :json, null: false, default: []
  end
end
