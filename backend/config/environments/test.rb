require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = false
  config.consider_all_requests_local = true
  config.action_dispatch.show_exceptions = :none
  config.active_support.deprecation = :stderr
  config.secret_key_base = "test-secret-key-base"
  config.session_store :cookie_store, key: "_satellite_reporting_test_session", secure: false
end
