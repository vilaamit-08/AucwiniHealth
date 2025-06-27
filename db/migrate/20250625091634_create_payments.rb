class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.references :user, null: true, foreign_key: true
      t.references :appointment, null: false, foreign_key: true
      t.string :razorpay_order_id
      t.string :razorpay_payment_id
      t.string :status
      t.integer :amount

      t.timestamps
    end
  end
end
