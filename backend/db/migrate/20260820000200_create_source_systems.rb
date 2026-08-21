class CreateSourceSystems < ActiveRecord::Migration[7.1]
  def change
    create_table :source_systems do |t|
      t.string :name, null: false
      t.string :source_type, null: false, default: "satellite"
      t.string :base_url
      t.boolean :enabled, null: false, default: true
      t.timestamps
    end
    add_index :source_systems, :name, unique: true
  end
end
