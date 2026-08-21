module Api
  module V1
    class CollectorRunsController < ApplicationController
      def index
        runs = CollectorRun.includes(:source_system).order(started_at: :desc)
        runs = runs.where(source_system_id: params[:source_system_id]) if params[:source_system_id].present?
        runs = runs.limit([params.fetch(:limit, 100).to_i, 500].min)

        render json: runs.map { |run| serialize(run) }
      end

      private

      def serialize(run)
        {
          id: run.id,
          source_system_id: run.source_system_id,
          source_system: run.source_system.name,
          collector: run.collector,
          status: run.status,
          started_at: run.started_at,
          finished_at: run.finished_at,
          records_seen: run.records_seen,
          records_written: run.records_written,
          error_message: run.error_message
        }
      end
    end
  end
end
