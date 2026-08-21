module Api
  module V1
    class CollectionsController < ApplicationController
      def create
        source = SourceSystem.enabled.find(params[:source_system_id])
        results = Satellite::CollectorOrchestrator.new(source).call(continue_on_error: true)
        render json: { source_system_id: source.id, source_system: source.name, results: results }, status: :ok
      end
    end
  end
end
