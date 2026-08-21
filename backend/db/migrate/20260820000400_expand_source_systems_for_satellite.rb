class ExpandSourceSystemsForSatellite < ActiveRecord::Migration[7.1]
  def change
    change_table :source_systems, bulk: true do |t|
      t.string :credential_key
      t.boolean :verify_ssl, null: false, default: true
      t.integer :api_timeout_seconds, null: false, default: 60
      t.datetime :last_collected_at
      t.string :last_collection_status
    end
  end
end
