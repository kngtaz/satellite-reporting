require_relative "boot"
require "rails/all"
Bundler.require(*Rails.groups)

module SatelliteReporting
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = false
    config.session_store :cookie_store,
      key: "_satellite_reporting_session",
      secure: ENV.fetch("SESSION_COOKIE_SECURE", "true") == "true",
      same_site: ENV.fetch("SESSION_COOKIE_SAME_SITE", "lax").to_sym,
      httponly: true

    config.middleware.use ActionDispatch::Cookies
    config.middleware.use config.session_store, config.session_options
  end
end
