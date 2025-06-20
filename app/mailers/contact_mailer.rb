class ContactMailer < ApplicationMailer
  default from: 'support@yourdomain.com'

  def thank_you_email(contact)
    @contact = contact
    mail(to: @contact.email, subject: 'Thank you for contacting us')
  end

  def admin_reply_email(contact, reply_message)
    @contact = contact
    @reply_message = reply_message
    mail(to: @contact.email, subject: "Reply to your support request")
  end
  
end