class AppointmentMailer < ApplicationMailer
  default from: 'ep.shiwani@gmail.com'

  def appointment_created(appointment)

    @appointment = appointment
    @doctor = appointment.doctor
    @patient = appointment.patient
    mail(
      to: ["abhishekkumarbangar11@gmail.com", @patient.email],
      from: 'ep.shiwani@gmail.com',
      subject: "Appointment Confirmation (#{@appointment.start_time.strftime('%d %b %Y, %I:%M %p')})"
    )

  end
end
