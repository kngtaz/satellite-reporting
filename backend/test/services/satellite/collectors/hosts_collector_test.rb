require "test_helper"
require_relative "../../../support/fake_satellite"

class HostsCollectorTest < ActiveSupport::TestCase
  include FakeSatellite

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

  test "persists managed hosts and point-in-time snapshots" do
    stub_satellite_get("/api/hosts", fixture: "hosts", query: hash_including("page" => "1", "per_page" => "250"))

    run = Satellite::Collectors::HostsCollector.new(@source).call

    assert_equal "success", run.status
    assert_equal 2, run.records_seen
    assert_equal 2, ManagedHost.where(source_system: @source).count
    assert_equal 2, HostSnapshot.where(source_system: @source).count
    assert_equal "Red Hat Enterprise Linux 9.6", ManagedHost.find_by!(remote_id: 101).operating_system
  end
end
