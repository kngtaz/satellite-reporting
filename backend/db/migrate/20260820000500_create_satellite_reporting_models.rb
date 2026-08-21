class CreateSatelliteReportingModels < ActiveRecord::Migration[7.1]
  def change
    create_table :organizations do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.string :label
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :organizations, [:source_system_id, :remote_id], unique: true

    create_table :locations do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :locations, [:source_system_id, :remote_id], unique: true

    create_table :managed_hosts do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.string :ip_address
      t.string :mac_address
      t.string :operating_system
      t.string :architecture
      t.string :organization_name
      t.string :location_name
      t.string :hostgroup_name
      t.string :content_view_name
      t.string :lifecycle_environment_name
      t.string :subscription_status
      t.string :global_status
      t.datetime :last_report_at
      t.datetime :last_seen_at
      t.jsonb :facts, null: false, default: {}
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :managed_hosts, [:source_system_id, :remote_id], unique: true
    add_index :managed_hosts, [:source_system_id, :name]

    create_table :content_views do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.string :label
      t.boolean :composite, null: false, default: false
      t.string :latest_version
      t.datetime :last_published_at
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :content_views, [:source_system_id, :remote_id], unique: true

    create_table :lifecycle_environments do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.string :label
      t.integer :prior_remote_id
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :lifecycle_environments, [:source_system_id, :remote_id], unique: true, name: "idx_lifecycle_env_source_remote"

    create_table :errata do |t|
      t.references :source_system, null: false, foreign_key: true
      t.string :remote_id, null: false
      t.string :errata_id
      t.string :title
      t.string :errata_type
      t.string :severity
      t.string :status
      t.datetime :issued_at
      t.datetime :updated_at_remote
      t.integer :applicable_host_count
      t.integer :installable_host_count
      t.jsonb :cves, null: false, default: []
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :errata, [:source_system_id, :remote_id], unique: true
    add_index :errata, :errata_id

    create_table :compliance_results do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :host_name
      t.string :policy_name
      t.string :status
      t.integer :passed
      t.integer :failed
      t.integer :othered
      t.datetime :reported_at
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :compliance_results, [:source_system_id, :remote_id], unique: true
    add_index :compliance_results, [:source_system_id, :host_name]

    create_table :subscription_usages do |t|
      t.references :source_system, null: false, foreign_key: true
      t.string :remote_id, null: false
      t.string :name
      t.string :product_id
      t.string :contract_number
      t.string :account_number
      t.integer :quantity
      t.integer :consumed
      t.integer :available
      t.datetime :starts_at
      t.datetime :ends_at
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :subscription_usages, [:source_system_id, :remote_id], unique: true

    create_table :repository_sync_statuses do |t|
      t.references :source_system, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :name, null: false
      t.string :product_name
      t.string :content_type
      t.string :sync_state
      t.datetime :last_sync_at
      t.datetime :last_sync_started_at
      t.string :last_sync_result
      t.jsonb :raw_data, null: false, default: {}
      t.timestamps
    end
    add_index :repository_sync_statuses, [:source_system_id, :remote_id], unique: true, name: "idx_repo_sync_source_remote"

    create_table :collector_runs do |t|
      t.references :source_system, null: false, foreign_key: true
      t.string :collector, null: false
      t.string :status, null: false, default: "running"
      t.datetime :started_at, null: false
      t.datetime :finished_at
      t.integer :records_seen, null: false, default: 0
      t.integer :records_written, null: false, default: 0
      t.text :error_message
      t.jsonb :metadata, null: false, default: {}
      t.timestamps
    end
    add_index :collector_runs, [:source_system_id, :collector, :started_at], name: "idx_collector_runs_lookup"
  end
end
