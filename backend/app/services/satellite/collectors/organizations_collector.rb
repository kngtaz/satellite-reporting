module Satellite
  module Collectors
    class OrganizationsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/api/organizations") do |results, _|
          results.each do |item|
            seen += 1
            written += upsert(Organization, item.fetch("id"), name: item["name"], label: item["label"], raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
