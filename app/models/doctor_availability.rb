# app/models/doctor_availability.rb
class DoctorAvailability < ApplicationRecord
  belongs_to :user

  validates :start_time, :end_time, presence: true
  validate :end_after_start

  private

  def end_after_start
    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
