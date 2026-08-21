class CollectorRun < ApplicationRecord
  belongs_to :source_system
  validates :collector, :status, :started_at, presence: true
end
