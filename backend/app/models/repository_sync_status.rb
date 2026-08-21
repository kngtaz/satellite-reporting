class RepositorySyncStatus < ApplicationRecord
  belongs_to :source_system
  validates :remote_id, :name, presence: true
end
