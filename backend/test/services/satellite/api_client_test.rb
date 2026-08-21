require "test_helper"

class SatelliteApiClientTest < ActiveSupport::TestCase
  setup do
    @source = SourceSystem.create!(
      name: "Test Satellite",
      source_type: "satellite",
      base_url: "https://satellite.example.test",
      credentials_prefix: "TEST",
      verify_ssl: true,
      enabled: true
    )
    ENV["TEST_SATELLITE_TOKEN"] = "test-token"
  end

  teardown { ENV.delete("TEST_SATELLITE_TOKEN") }

  test "gets JSON using bearer authentication" do
    stub_request(:get, "https://satellite.example.test/api/status")
      .with(headers: { "Authorization" => "Bearer test-token" })
      .to_return(status: 200, body: '{"version":"6.19"}', headers: { "Content-Type" => "application/json" })

    result = Satellite::ApiClient.new(@source).get("/api/status")
    assert_equal "6.19", result["version"]
  end

  test "raises a useful error for a failed request" do
    stub_request(:get, "https://satellite.example.test/api/hosts")
      .to_return(status: 500, body: "boom")

    error = assert_raises(Satellite::ApiClient::Error) do
      Satellite::ApiClient.new(@source).get("/api/hosts")
    end
    assert_match(/HTTP 500/, error.message)
  end
end
