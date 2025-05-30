class Role < ApplicationRecord
	has_many :users

	validates :name, presence: true, uniqueness: true
	
  def self.ransackable_attributes(auth_object = nil)
    ["id", "name", "created_at", "updated_at"]
  end
end
