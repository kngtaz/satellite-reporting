module Satellite
  module Collectors
    class ErrataCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/katello/api/errata") do |results, _|
          results.each do |item|
            seen += 1
            remote_id = (item["id"] || item["errata_id"]).to_s
            written += upsert(Erratum, remote_id, errata_id: item["errata_id"] || item["id"].to_s,
              title: item["title"], errata_type: item["type"], severity: item["severity"], status: item["status"],
              issued_at: parse_time(item["issued"]), updated_at_remote: parse_time(item["updated"]),
              applicable_host_count: item["applicable_hosts"].is_a?(Array) ? item["applicable_hosts"].length : item["applicable_host_count"],
              installable_host_count: item["installable_hosts"].is_a?(Array) ? item["installable_hosts"].length : item["installable_host_count"],
              cves: item["cves"] || [], raw_data: item)
          end
        end
        [seen, written]
      end
    end
  end
end
