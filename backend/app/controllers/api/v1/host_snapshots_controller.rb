module Api
  module V1
    class HostSnapshotsController < ApplicationController
      before_action :require_login!
      skip_forgery_protection only: [:create]

      def index
        rows = HostSnapshot.includes(:source_system).latest_first.limit(1000)
        render json: rows.as_json(include: { source_system: { only: [:id, :name] } })
      end

      def create
        snapshot = HostSnapshot.create!(snapshot_params)
        render json: snapshot, status: :created
      end

      private

      def snapshot_params
        params.require(:host_snapshot).permit(
          :source_system_id, :hostname, :organization, :location,
          :operating_system, :compliance_status, :security_risk,
          :subscription_status, :captured_at, facts: {}
        )
      end
    end
  end
end
