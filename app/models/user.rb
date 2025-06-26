class User < ApplicationRecord
    has_secure_password
    has_one_attached :image
    has_many :doctor_appointments, class_name: 'Appointment', foreign_key: 'doctor_id'
    has_many :patient_appointments, class_name: 'Appointment', foreign_key: 'patient_id'
    has_many :blogs, dependent: :destroy
    validates :email, presence: true, uniqueness: true
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :username, presence: true, uniqueness: true
    validates :password,
            length: { minimum: 6 },
            if: -> { new_record? || !password.nil? }

    belongs_to :role
    has_many :doctor_availabilities, dependent: :destroy
    has_many :contacts, class_name: 'Contact'
    has_many :payments, class_name: 'Payment' , dependent: :nullify

    # serialize :custom_speciality, Array

    # enum speciality: {
    #     internal_medicine: 0,
    #     family_medicine: 1,
    #     pediatrics: 2,
    #     obstetrics_gynecology: 3,
    #     general_surgery: 4,
    #     orthopedic_surgery: 5,
    #     psychiatry: 6,
    #     neurology: 7,
    #     dermatology: 8,
    #     ophthalmology: 9,
    #     ent: 10,
    #     emergency_medicine: 11,
    #     anesthesiology: 12,
    #     radiology: 13,
    #     pathology: 14,
    #     urology: 15,
    #     cardiology: 16,
    #     pulmonology: 17,
    #     oncology: 18,
    #     nephrology: 19,
    #     other: 99
    #   }

    # def display_speciality
    #   other? ? custom_speciality : speciality.humanize
    # end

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
