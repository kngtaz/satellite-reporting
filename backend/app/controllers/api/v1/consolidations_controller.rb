module Api
  module V1
    class ConsolidationsController < ApplicationController
      before_action :require_login!
      skip_forgery_protection only: [:create]

      def create
        result = ConsolidationService.new.run!
        render json: result
      end
    end
  end
end
