class User < ApplicationRecord
    has_secure_password
    has_one_attached :image
    validates :email, presence: true, uniqueness: true
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :username, presence: true, uniqueness: true
    validates :password,
            length: { minimum: 6 },
            if: -> { new_record? || !password.nil? }
    belongs_to :role
    def self.ransackable_associations(auth_object = nil)
      ["role"]
    end

    def self.ransackable_attributes(auth_object = nil)
      ["id", "name", "email", "username", "created_at", "updated_at"]
    end
end
