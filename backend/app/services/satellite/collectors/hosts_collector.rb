module Satellite
  module Collectors
    class HostsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/api/hosts", { thin: false }) do |results, _|
          results.each do |item|
            seen += 1
            attrs = {
              name: item["name"], ip_address: item["ip"], mac_address: item["mac"],
              operating_system: item.dig("operatingsystem", "title") || item["operating_system_name"],
              architecture: item.dig("architecture", "name") || item["architecture_name"],
              organization_name: item.dig("organization", "name") || item["organization_name"],
              location_name: item.dig("location", "name") || item["location_name"],
              hostgroup_name: item.dig("hostgroup", "name") || item["hostgroup_name"],
              content_view_name: item.dig("content_view", "name") || item["content_view_name"],
              lifecycle_environment_name: item.dig("lifecycle_environment", "name") || item["lifecycle_environment_name"],
              subscription_status: item["subscription_status_label"] || item["subscription_status"],
              global_status: item["global_status_label"] || item["global_status"],
              last_report_at: parse_time(item["last_report"]),
              last_seen_at: parse_time(item["last_seen"] || item["last_checkin"]),
              facts: item["facts"] || {}, raw_data: item
            }
            written += upsert(ManagedHost, item.fetch("id"), attrs)
            HostSnapshot.create!(source_system: source, hostname: item["name"], organization: attrs[:organization_name],
              location: attrs[:location_name], operating_system: attrs[:operating_system],
              compliance_status: item["compliance_status"], subscription_status: attrs[:subscription_status],
              security_risk: item["security_risk"], facts: attrs[:facts], captured_at: Time.current)
          end
        end
        [seen, written]
      end
    end
  end
end
