# app/models/appointment.rb
class Appointment < ApplicationRecord
  belongs_to :doctor, class_name: 'User'
  belongs_to :patient, class_name: 'User'
  has_many :doctor_availabilities, dependent: :destroy
  has_one :payment, class_name: 'Payment', dependent: :destroy

  validates :start_time, :end_time, presence: true
  validate :doctor_and_patient_are_different

  def doctor_and_patient_are_different
    errors.add(:base, "Doctor and patient cannot be the same user") if doctor_id == patient_id
  end
  def self.ransackable_associations(auth_object = nil)
    ["doctor", "patient"]
  end

  def self.ransackable_attributes(auth_object = nil)
    ["id", "doctor_id", "patient_id", "start_time", "end_time", "created_at", "updated_at"]
  end
end
