# app/controllers/api_controller.rb

class ApiController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  def not_found
    render json: { error: 'not_found' }, status: :not_found
  end

  def authorize_request
    token = request.headers['token']&.split(' ')&.last

    return render json: { error: 'Missing token' }, status: :unauthorized if token.blank?

    decoded = JsonWebToken.decode(token)
    return render json: { error: 'Invalid or expired token' }, status: :unauthorized if decoded.blank?

    @current_user = User.find_by(id: decoded[:user_id])
    return render json: { error: 'User not found' }, status: :unauthorized unless @current_user

    rescue JWT::ExpiredSignature
      render json: { error: 'Token has expired' }, status: :unauthorized
    rescue JWT::DecodeError => e
      render json: { error: "Token decode error: #{e.message}" }, status: :unauthorized
    rescue => e
      render json: { error: "Authorization error: #{e.message}" }, status: :unauthorized
  end
end
