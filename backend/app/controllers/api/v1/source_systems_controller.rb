module Api
  module V1
    class SourceSystemsController < ApplicationController
      before_action :require_login!
      skip_forgery_protection only: [:create]

      def index
        render json: SourceSystem.order(:name)
      end

      def show
        render json: SourceSystem.find(params[:id])
      end

      def create
        source = SourceSystem.create!(source_params)
        render json: source, status: :created
      end

      private

      def source_params
        params.require(:source_system).permit(:name, :source_type, :base_url, :enabled)
      end
    end
  end
end
