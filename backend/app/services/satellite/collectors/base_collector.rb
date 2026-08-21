module Satellite
  module Collectors
    class BaseCollector
      attr_reader :source, :client, :run

      def initialize(source_system, client: nil)
        @source = source_system
        @client = client || Satellite::ApiClient.new(source_system)
      end

      def call
        @run = source.collector_runs.create!(collector: self.class.name, status: "running", started_at: Time.current)
        seen, written = collect
        run.update!(status: "success", finished_at: Time.current, records_seen: seen, records_written: written)
        source.update!(last_collected_at: Time.current, last_collection_status: "success")
        run
      rescue StandardError => e
        run&.update!(status: "failed", finished_at: Time.current, error_message: "#{e.class}: #{e.message}")
        source.update_columns(last_collection_status: "failed") if source.persisted?
        Rails.logger.error("#{self.class.name} failed for #{source.name}: #{e.class}: #{e.message}")
        raise
      end

      private

      def upsert(model, remote_id, attributes)
        record = model.find_or_initialize_by(source_system: source, remote_id: remote_id)
        record.assign_attributes(attributes)
        record.save!
        1
      end

      def parse_time(value)
        return nil if value.blank?
        Time.zone.parse(value.to_s)
      rescue ArgumentError
        nil
      end
    end
  end
end
