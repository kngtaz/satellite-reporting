module Satellite
  module Collectors
    class LifecycleEnvironmentsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/katello/api/environments") do |results, _|
          results.each do |item|
            seen += 1
            written += upsert(LifecycleEnvironment, item.fetch("id"), name: item["name"], label: item["label"],
              prior_remote_id: item.dig("prior", "id") || item["prior_id"], raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
