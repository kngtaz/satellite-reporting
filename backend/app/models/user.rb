class User < ApplicationRecord
  has_secure_password validations: false

  validates :login, presence: true, uniqueness: true
  validates :display_name, presence: true
end
