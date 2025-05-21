class ApiController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  def not_found
    render json: { error: 'not_found' }
  end

  def authorize_request
    header = request.headers['token']
    if header.blank?
      return render json: { error: 'Missing token' }, status: :unauthorized
    end

    token = header.split(' ').last

    begin
      decoded = JsonWebToken.decode(token)
      if decoded.nil?
        render json: { error: 'Invalid or expired token' }, status: :unauthorized and return
      end

      @current_user = User.find(decoded[:user_id])
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: e.message }, status: :unauthorized
    rescue JWT::DecodeError => e
      render json: { errors: e.message }, status: :unauthorized
    end
  end
end
