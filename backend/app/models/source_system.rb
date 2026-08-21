class SourceSystem < ApplicationRecord
  has_many :host_snapshots, dependent: :destroy
  has_many :organizations, dependent: :destroy
  has_many :locations, dependent: :destroy
  has_many :managed_hosts, dependent: :destroy
  has_many :content_views, dependent: :destroy
  has_many :lifecycle_environments, dependent: :destroy
  has_many :errata, class_name: "Erratum", dependent: :destroy
  has_many :compliance_results, dependent: :destroy
  has_many :subscription_usages, dependent: :destroy
  has_many :repository_sync_statuses, dependent: :destroy
  has_many :collector_runs, dependent: :destroy

  validates :name, :source_type, presence: true
  validates :name, uniqueness: true

  scope :enabled, -> { where(enabled: true) }

  def credentials_prefix
    (credential_key.presence || name).upcase.gsub(/[^A-Z0-9]+/, "_")
  end
end
