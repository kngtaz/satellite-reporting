class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_login!
    return if current_user

    render json: { error: "authentication_required" }, status: :unauthorized
  end

  helper_method :current_user
end
