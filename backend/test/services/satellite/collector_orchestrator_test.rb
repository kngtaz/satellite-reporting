require "test_helper"

class CollectorOrchestratorTest < ActiveSupport::TestCase
  class SuccessfulCollector
    def initialize(source); @source = source; end
    def call
      @source.collector_runs.create!(collector: self.class.name, status: "success", started_at: Time.current,
                                    finished_at: Time.current, records_seen: 1, records_written: 1)
    end
  end

  class FailedCollector
    def initialize(_source); end
    def call = raise(StandardError, "simulated collector failure")
  end

  test "continues after one collector fails" do
    source = SourceSystem.create!(name: "Test", source_type: "satellite", base_url: "https://example.test",
                                  credentials_prefix: "TEST", enabled: true)
    result = Satellite::CollectorOrchestrator.new(source, collectors: [FailedCollector, SuccessfulCollector]).call

    assert_equal "failed", result.first[:status]
    assert_equal "success", result.last[:status]
  end
end
