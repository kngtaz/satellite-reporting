module Satellite
  module Collectors
    class SubscriptionsCollector < BaseCollector
      def collect
        seen = written = 0
        client.paged_get("/katello/api/subscriptions") do |results, _|
          results.each do |item|
            seen += 1
            remote_id = (item["id"] || item["cp_id"] || item["subscription_id"]).to_s
            quantity = integer_or_nil(item["quantity"])
            consumed = integer_or_nil(item["consumed"] || item["consumed_quantity"])
            available = quantity && consumed ? quantity - consumed : integer_or_nil(item["available"])
            written += upsert(SubscriptionUsage, remote_id, name: item["name"], product_id: item["product_id"],
              contract_number: item["contract_number"], account_number: item["account_number"], quantity: quantity,
              consumed: consumed, available: available, starts_at: parse_time(item["start_date"] || item["starts_at"]),
              ends_at: parse_time(item["end_date"] || item["ends_at"]), raw_data: item)
          end
        end
        [seen, written]
      end

      private

      def integer_or_nil(value)
        Integer(value) if value.present?
      rescue ArgumentError, TypeError
        nil
      end
    end
  end
end
