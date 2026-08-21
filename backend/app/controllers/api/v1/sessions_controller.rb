module Api
  module V1
    class SessionsController < ApplicationController
      skip_forgery_protection only: [:create, :destroy]

      def create
        result = AuthenticationService.new.authenticate(
          username: params.require(:username),
          password: params.require(:password)
        )

        unless result.success?
          return render json: { error: result.error }, status: :unauthorized
        end

        session[:user_id] = result.user.id
        render json: serialize_user(result.user)
      end

      def destroy
        reset_session
        head :no_content
      end

      def show
        require_login!
        return if performed?
        render json: serialize_user(current_user)
      end

      private

      def serialize_user(user)
        { id: user.id, login: user.login, display_name: user.display_name, email: user.email }
      end
    end
  end
end
