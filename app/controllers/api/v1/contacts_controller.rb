
class Api::V1::ContactsController < ApiController
  before_action :authorize_request

  def create
    contact = Contact.new(contact_params)
    contact.user_id = @current_user&.id if request.headers['token'].present?
    if contact.save
        ContactMailer.thank_you_email(contact).deliver_later
        render json: { message: 'Thank you for contacting us!' }, status: :created
    else
        render json: { errors: contact.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def contact_params
    params.require(:contacts).permit(:name, :email, :subject, :message)
  end
end
