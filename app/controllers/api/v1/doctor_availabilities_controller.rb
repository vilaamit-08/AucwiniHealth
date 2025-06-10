# app/controllers/api/v1/doctor_availabilities_controller.rb
class Api::V1::DoctorAvailabilitiesController < ApiController
  before_action :authorize_request

   MAX_AVAILABLE_DAYS = 30
   def create
     doctor = current_user_from_token
     raw_time = params[:time_slot] || ''  # expecting "2025/07/05 10:00 to 18:00" in param 'time_slot'

     # Parse custom format: "2025/07/05 10:00 to 18:00"
     # Split by 'to', take date from first part, use hours from both sides

     begin
       date_part, times_part = raw_time.split(' ', 2)  # "2025/07/05", "10:00 to 18:00"
       start_time_str, _, end_time_str = times_part.partition('to').map(&:strip) # "10:00", "18:00"

       # Construct full datetime strings with date
       start_time = Time.parse("#{date_part.gsub('/', '-')} #{start_time_str}")
       end_time = Time.parse("#{date_part.gsub('/', '-')} #{end_time_str}")
     rescue ArgumentError, NoMethodError
       return render json: { error: 'Invalid time slot format. Use "YYYY/MM/DD HH:MM to HH:MM"' }, status: :bad_request
     end

     # Same rest of your validations from here...
     if start_time < Time.zone.now
       return render json: { error: 'Cannot add availability in the past' }, status: :unprocessable_entity
     end

     if (end_time - start_time) > 2.days
       return render json: { error: 'Slot cannot be longer than 2 days' }, status: :unprocessable_entity
     end

     if start_time.to_date > Date.today + MAX_AVAILABLE_DAYS
       return render json: { error: "Availability can only be added up to #{MAX_AVAILABLE_DAYS} days in advance" }, status: :unprocessable_entity
     end

     if doctor.doctor_availabilities.exists?(start_time: start_time, end_time: end_time)
       return render json: { error: 'This time slot already exists.' }, status: :unprocessable_entity
     end

     availability = doctor.doctor_availabilities.new(
       start_time: start_time,
       end_time: end_time
     )

     if availability.save
       render json: { message: 'Availability set successfully.', availability: availability, user: doctor }, status: :created
     else
       render json: { errors: availability.errors.full_messages }, status: :unprocessable_entity
     end
   end


  def index
    doctor = current_user_from_token
    availability = doctor.doctor_availabilities
    render json: { availability: availability, user: doctor }
  end

  private

  def current_user_from_token
    token = request.headers['token']&.split(' ')&.last
    user_id = JsonWebToken.decode(token)['user_id'] rescue nil
    User.find_by(id: user_id)
  end
end
