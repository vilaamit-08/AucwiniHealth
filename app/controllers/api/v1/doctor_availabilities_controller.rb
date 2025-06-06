# app/controllers/api/v1/doctor_availabilities_controller.rb
class Api::V1::DoctorAvailabilitiesController < ApiController
  before_action :authorize_request

  def create
    doctor = current_user_from_token

    begin
      start_time = Time.parse(params[:start_time])
      end_time = Time.parse(params[:end_time])
    rescue ArgumentError
      return render json: { error: 'Invalid date format' }, status: :bad_request
    end
    
    availability = doctor.doctor_availabilities.new(
      start_time: start_time,
      end_time: end_time 
    )

    if availability.save
      render json: { message: 'Availability set successfully.', availability: availability, user: current_user_from_token}, status: :created
    else
      render json: { errors: availability.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    doctor = current_user_from_token
    availability = doctor.doctor_availabilities
    render json: {availability: availability, user: current_user_from_token}
  end


  private

  def current_user_from_token
    token = request.headers['token']&.split(' ')&.last
    user_id = JsonWebToken.decode(token)['user_id'] rescue nil
    User.find_by(id: user_id)
  end
end
