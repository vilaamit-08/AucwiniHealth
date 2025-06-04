class User < ApplicationRecord
    has_secure_password
    has_one_attached :image
    has_many :doctor_appointments, class_name: 'Appointment', foreign_key: 'doctor_id'
    has_many :patient_appointments, class_name: 'Appointment', foreign_key: 'patient_id'
    validates :email, presence: true, uniqueness: true
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :username, presence: true, uniqueness: true
    validates :password,
            length: { minimum: 6 },
            if: -> { new_record? || !password.nil? }
    belongs_to :role
    has_many :doctor_availabilities, dependent: :destroy
    def self.ransackable_associations(auth_object = nil)
      ["role"]
    end

    def doctor?
      role&.name == 'doctor'
    end

    def patient?
      role&.name == 'patient'
    end
    def self.ransackable_attributes(auth_object = nil)
      ["id", "name", "email", "username", "created_at", "updated_at"]
    end
end
