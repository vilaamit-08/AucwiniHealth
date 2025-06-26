class Api::V1::PaymentsController < ApiController
  before_action :authorize_request

  # Create Razorpay order & save payment (status: pending)
  def create_order
    amount = params[:amount].to_i * 100 # paise
    appointment_id = params[:appointment_id]

    appointment = Appointment.find_by(id: appointment_id)
    return render json: { error: "Appointment not found" }, status: :not_found unless appointment

    receipt_id = "receipt_#{SecureRandom.hex(5)}"
    order = Razorpay::Order.create(amount: amount, currency: 'INR', receipt: receipt_id)

    payment = Payment.create!( user: @current_user,appointment: appointment, 
      razorpay_order_id: order.id, status: 'pending', amount: amount )

    render json: { order_id: order.id, amount: order.amount, currency: order.currency, receipt: order.receipt, 
      payment_id: payment.id }, status: :ok
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # Verify payment & update record
  def verify_payment
    order_id   = params[:razorpay_order_id]
    payment_id = params[:razorpay_payment_id]
    signature  = params[:razorpay_signature]

    payment_record = Payment.find_by(razorpay_order_id: order_id)

    return render json: { error: "Payment not found" }, status: :not_found unless payment_record

    generated_signature = OpenSSL::HMAC.hexdigest( 'SHA256', ENV['RAZORPAY_SECRET'], "#{order_id}|#{payment_id}" )

    if generated_signature == signature
      payment_record.update!( razorpay_payment_id: payment_id, status: 'success' )
      render json: { message: "Payment verified and updated.", payment: payment_record }, status: :ok
    else
      payment_record.update!(status: 'failed')
      render json: { message: "Signature verification failed." }, status: :unauthorized
    end
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
  end
end


# for getting signature in console do this(FE implement then after create payment he will got singature then we will use here) , after create_order we get it

#  order_id = "order_QljbR2goFhhGZX"
#  payment_id = 1
#  secret = ENV['RAZORPAY_SECRET']
#  signature = OpenSSL::HMAC.hexdigest("SHA256", secret, "#{order_id}|#{payment_id}")

