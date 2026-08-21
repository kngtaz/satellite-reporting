require "test_helper"

class SourceSystemTest < ActiveSupport::TestCase
  test "requires a unique source name" do
    SourceSystem.create!(name: "Enterprise", source_type: "satellite", base_url: "https://sat1.example.test")
    duplicate = SourceSystem.new(name: "Enterprise", source_type: "satellite", base_url: "https://sat2.example.test")
    assert_not duplicate.valid?
  end

  test "builds the environment credential prefix from credential_key" do
    source = SourceSystem.new(name: "Enterprise Satellite", credential_key: "ENT PROD")

    assert_equal "ENT_PROD", source.credentials_prefix
  end

  test "falls back to source name when credential_key is blank" do
    source = SourceSystem.new(name: "Enterprise Satellite")

    assert_equal "ENTERPRISE_SATELLITE", source.credentials_prefix
  end
end
