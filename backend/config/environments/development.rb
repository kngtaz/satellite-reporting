require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.active_support.deprecation = :log
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE", "development-secret-key-base-change-me")
end
