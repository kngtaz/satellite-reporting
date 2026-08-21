module Satellite
  class CollectorOrchestrator
    DEFAULT_COLLECTORS = [
      Collectors::OrganizationsCollector,
      Collectors::LocationsCollector,
      Collectors::HostsCollector,
      Collectors::ContentViewsCollector,
      Collectors::LifecycleEnvironmentsCollector,
      Collectors::ErrataCollector,
      Collectors::ComplianceCollector,
      Collectors::SubscriptionsCollector,
      Collectors::RepositorySyncCollector
    ].freeze

    def initialize(source_system, collectors: DEFAULT_COLLECTORS)
      @source = source_system
      @collectors = collectors
    end

    def call(continue_on_error: true)
      @collectors.map do |collector_class|
        begin
          run = collector_class.new(@source).call
          { collector: collector_class.name, status: run.status, records_written: run.records_written }
        rescue StandardError => e
          raise unless continue_on_error
          { collector: collector_class.name, status: "failed", error: e.message }
        end
      end
    end
  end
end
