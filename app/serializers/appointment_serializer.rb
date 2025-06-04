# app/serializers/appointment_serializer.rb
class AppointmentSerializer < ActiveModel::Serializer
  attributes :id, :start_time, :end_time, :status

  belongs_to :doctor, serializer: UserSerializer
  belongs_to :patient, serializer: UserSerializer
end
