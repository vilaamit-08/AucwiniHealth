# app/mailers/user_mailer.rb
class UserMailer < ApplicationMailer
  default from: 'no-reply@example.com' # Replace with your email

  def welcome_email(user)
    @user = user
    mail(to: @user.email, subject: 'Welcome to Aucwini Health')
  end
end
class UserMailer < ApplicationMailer
end
