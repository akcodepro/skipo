class CreateHevyConnections < ActiveRecord::Migration[8.1]
  def change
    create_table :hevy_connections do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :hevy_user_id, null: false
      t.text :access_token, null: false
      t.text :refresh_token, null: false
      t.datetime :expires_at, null: false
      t.string :username

      t.timestamps

      t.index :hevy_user_id, unique: true
    end
  end
end
