class HostSnapshot < ApplicationRecord
  belongs_to :source_system

  validates :hostname, :captured_at, presence: true

  scope :latest_first, -> { order(captured_at: :desc) }
end
