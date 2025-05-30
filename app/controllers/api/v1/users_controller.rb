# app/controllers/api/v1/users_controller.rb

class Api::V1::UsersController < ApiController
  before_action :authorize_request, except: %i[create]
  before_action :find_user, except: %i[create]

  def index
    render json: { current_user: @current_user, all_user: ActiveModel::Serializer::CollectionSerializer.new(User.all, serializer: UserSerializer) }, status: :ok
  end

  def create
    @user = User.new(user_params)
    if @user.save
      token = JsonWebToken.encode(user_id: @user.id)
      render json: { user: @user, token: token }, status: :created
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @current_user.update(user_params)
      render json: @current_user, status: :ok
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    head :no_content
  end

  private

  def find_user
    token = request.headers['token']&.split(' ')&.last
    @current_user = User.find_by_id(JsonWebToken.decode(token)["user_id"])
  rescue ActiveRecord::RecordNotFound
    render json: { errors: 'User not found' }, status: :not_found
  end

  def user_params
    params.permit(
      :name, :username, :email, :password, :password_confirmation,
      :location, :age, :specialties, :city, :state, :country, :address
    )
  end
end
