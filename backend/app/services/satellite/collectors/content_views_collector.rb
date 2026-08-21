module Satellite
  module Collectors
    class ContentViewsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/katello/api/content_views") do |results, _|
          results.each do |item|
            seen += 1
            version = item["latest_version"] || item.dig("latest_version", "version") || item["version"]
            written += upsert(ContentView, item.fetch("id"), name: item["name"], label: item["label"],
              composite: !!item["composite"], latest_version: version.to_s.presence,
              last_published_at: parse_time(item["last_published"] || item["updated_at"]), raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
