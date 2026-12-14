class AddUserToPassEstimates < ActiveRecord::Migration[8.1]
  def change
    # まだ 1 行もないので、null: false で足せる
    add_reference :pass_estimates, :user, null: false, foreign_key: true
  end
end
