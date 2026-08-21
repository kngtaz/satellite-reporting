class Erratum < ApplicationRecord
  self.table_name = "errata"
  belongs_to :source_system
  validates :remote_id, presence: true
end
