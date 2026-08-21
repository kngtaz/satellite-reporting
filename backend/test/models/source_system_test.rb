require "test_helper"

class SourceSystemTest < ActiveSupport::TestCase
  test "requires a unique source name" do
    SourceSystem.create!(name: "Enterprise", source_type: "satellite", base_url: "https://sat1.example.test")
    duplicate = SourceSystem.new(name: "Enterprise", source_type: "satellite", base_url: "https://sat2.example.test")
    assert_not duplicate.valid?
  end
end
