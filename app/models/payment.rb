class Payment < ApplicationRecord
  belongs_to :user, class_name: 'User'
  belongs_to :appointment, class_name: 'Appointment'
  # validates :razorpay_order_id, :razorpay_payment_id, :status, :amount, presence: true

  enum status: { pending: 'pending', success: 'success', failed: 'failed' }

  def self.ransackable_attributes(auth_object = nil)
    ["id", "razorpay_order_id", "razorpay_payment_id", "status", "amount", "created_at", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["user", "appointment"]
  end
end
