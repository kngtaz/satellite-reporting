class CreateHostSnapshots < ActiveRecord::Migration[7.1]
  def change
    create_table :host_snapshots do |t|
      t.references :source_system, null: false, foreign_key: true
      t.string :hostname, null: false
      t.string :organization
      t.string :location
      t.string :operating_system
      t.string :compliance_status
      t.string :security_risk
      t.string :subscription_status
      t.jsonb :facts, null: false, default: {}
      t.datetime :captured_at, null: false
      t.timestamps
    end

    add_index :host_snapshots, [:source_system_id, :hostname, :captured_at], name: "idx_host_snapshots_lookup"
    add_index :host_snapshots, :facts, using: :gin
  end
end
