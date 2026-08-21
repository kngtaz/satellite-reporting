class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :login, null: false
      t.string :display_name, null: false
      t.string :email
      t.string :password_digest
      t.boolean :external, null: false, default: true
      t.timestamps
    end
    add_index :users, :login, unique: true
  end
end
