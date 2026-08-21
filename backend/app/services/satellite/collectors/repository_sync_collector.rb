module Satellite
  module Collectors
    class RepositorySyncCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/katello/api/repositories") do |results, _|
          results.each do |item|
            seen += 1
            sync = item["last_sync"] || {}
            written += upsert(RepositorySyncStatus, item.fetch("id"), name: item["name"],
              product_name: item.dig("product", "name") || item["product_name"], content_type: item["content_type"],
              sync_state: item["sync_state"] || sync["state"], last_sync_at: parse_time(sync["ended_at"] || item["last_sync_at"]),
              last_sync_started_at: parse_time(sync["started_at"]), last_sync_result: sync["result"] || item["last_sync_result"], raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
