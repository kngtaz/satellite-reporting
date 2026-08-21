module Satellite
  module Collectors
    class LocationsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/api/locations") do |results, _|
          results.each do |item|
            seen += 1
            written += upsert(Location, item.fetch("id"), name: item["name"], raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
