module Api
  module V1
    class ReportsController < ApplicationController
      before_action :require_login!

      def summary
        latest = ConsolidationService.new.latest_per_host

        render json: {
          totals: {
            hosts: latest.size,
            compliant: latest.count { |h| h.compliance_status == "compliant" },
            noncompliant: latest.count { |h| h.compliance_status == "noncompliant" },
            at_risk: latest.count { |h| %w[high critical].include?(h.security_risk) }
          },
          by_source: latest.group_by { |h| h.source_system.name }.map do |name, rows|
            {
              name: name,
              hosts: rows.size,
              compliant: rows.count { |h| h.compliance_status == "compliant" },
              noncompliant: rows.count { |h| h.compliance_status == "noncompliant" }
            }
          end,
          hosts: latest.first(250).map do |h|
            {
              id: h.id,
              hostname: h.hostname,
              source: h.source_system.name,
              organization: h.organization,
              location: h.location,
              operating_system: h.operating_system,
              compliance_status: h.compliance_status,
              security_risk: h.security_risk,
              subscription_status: h.subscription_status,
              captured_at: h.captured_at
            }
          end
        }
      end
    end
  end
end
