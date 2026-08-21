class SubscriptionUsage < ApplicationRecord
  belongs_to :source_system
  validates :remote_id, presence: true
end
