module Satellite
  module Collectors
    class ComplianceCollector < BaseCollector
      def collect
        seen = written = 0
        # OpenSCAP/foreman_scap exposes ARF reports below /api/compliance in supported plugin installations.
        client.paged_get("/api/compliance/arf_reports") do |results, _|
          results.each do |item|
            seen += 1
            written += upsert(ComplianceResult, item.fetch("id"), host_name: item.dig("host", "name") || item["host_name"],
              policy_name: item.dig("policy", "name") || item["policy_name"], status: item["status_label"] || item["status"],
              passed: item["passed"], failed: item["failed"], othered: item["othered"],
              reported_at: parse_time(item["reported_at"] || item["created_at"]), raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
