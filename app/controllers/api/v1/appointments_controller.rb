# app/controllers/api/v1/appointments_controller.rb
class Api::V1::AppointmentsController < ApiController
  before_action :authorize_request

  def create
    @current_user = current_user_from_token
    other_user = User.find_by(id: params[:other_user_id])

    return render json: { error: 'User not found.' }, status: :not_found unless other_user

    doctor, patient = assign_roles(@current_user, other_user)
    return render json: { error: 'Booking allowed only between a doctor and a patient.' }, status: :unprocessable_entity unless doctor && patient

    start_time = Time.parse(params[:start_time]) rescue nil
    end_time = Time.parse(params[:end_time]) rescue nil

    return render json: { error: 'Invalid start or end time.' }, status: :bad_request unless start_time && end_time

    unless slot_within_doctor_availability?(doctor, start_time, end_time)
      return render json: { error: 'Requested time is outside doctor availability.' }, status: :unprocessable_entity
    end

    if overlapping_appointment_exists?(doctor, start_time, end_time)
      return render json: { error: 'Doctor already has an appointment during this time.' }, status: :unprocessable_entity
    end

    appointment = Appointment.new(doctor: doctor, patient: patient, start_time: start_time, end_time: end_time)

    if appointment.save
      AppointmentMailer.appointment_created(Appointment.last).deliver_now
      render json: { message: 'Appointment booked successfully', appointment: AppointmentSerializer.new(appointment) }, status: :created
    else
      render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    @current_user = current_user_from_token

    appointments = Appointment
      .includes(:doctor, :patient)
      .where("doctor_id = ? OR patient_id = ?", @current_user.id, @current_user.id)
      .order(start_time: :asc)

    render json: {
      appointments: ActiveModel::Serializer::CollectionSerializer.new(
        appointments,
        serializer: AppointmentSerializer
      )
    }, status: :ok
  end

  def available_slots
    # @current_user = current_user_from_token
    doctor = User.find_by(id: params[:doctor_id])
    date = Date.parse(params[:date]) rescue nil

    return render json: { error: 'Invalid date' }, status: :bad_request unless date
    return render json: { error: 'Doctor not found' }, status: :not_found unless doctor

    if date < Date.today
      return render json: { error: 'Cannot view available slots for past dates' }, status: :unprocessable_entity
    end

    slots = []
    doctor.doctor_availabilities.where("DATE(start_time) = ?", date).each do |availability|
      slot_start = availability.start_time
      while slot_start + 30.minutes <= availability.end_time
        slot_end = slot_start + 30.minutes
        unless overlapping_appointment_exists?(doctor, slot_start, slot_end)
          slots << {
            start_time: slot_start.strftime("%H:%M"),
            end_time: slot_end.strftime("%H:%M")
          }
        end
        slot_start = slot_end
      end
    end

    render json: { date: date, available_slots: slots }
  end

  private

  def current_user_from_token
    token = request.headers['token']&.split(' ')&.last
    user_id = JsonWebToken.decode(token)['user_id'] rescue nil
    User.find_by(id: user_id)
  end

  def assign_roles(user1, user2)
    if user1.doctor? && user2.patient?
      [user1, user2]
    elsif user1.patient? && user2.doctor?
      [user2, user1]
    else
      [nil, nil]
    end
  end

  def overlapping_appointment_exists?(doctor, start_time, end_time)
    Appointment.where(doctor: doctor)
               .where("start_time < ? AND end_time > ?", end_time, start_time)
               .exists?
  end

  def slot_within_doctor_availability?(doctor, start_time, end_time)
    doctor.doctor_availabilities.any? do |availability|
      availability.start_time <= start_time && availability.end_time >= end_time
    end
  end
end
