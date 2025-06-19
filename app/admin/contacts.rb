ActiveAdmin.register Contact do
  permit_params :name, :email, :subject, :message, :user_id

  # INDEX PAGE
  index do
    selectable_column
    id_column
    column :name
    column :email
    column :subject
    column :message
    column :user
    column :created_at
    actions
  end

  # FILTERS
  filter :name
  filter :email
  filter :subject
  filter :user
  filter :created_at

  # SHOW PAGE
  show do
    attributes_table do
      row :id
      row :name
      row :email
      row :subject
      row :message
      row :user
      row :created_at
      row :updated_at
    end
  end

  # FORM FOR NEW/EDIT
  form do |f|
    f.inputs do
      f.input :user
      f.input :name
      f.input :email
      f.input :subject
      f.input :message
    end
    f.actions
  end

  # CUSTOM ACTION: Reply via Email
  member_action :reply_email, method: [:get, :post] do
    @contact = Contact.find(params[:id])

    if request.post?
      reply_message = params[:reply_message]

      # Send email via mailer
      ContactMailer.admin_reply_email(@contact, reply_message).deliver_now

      redirect_to admin_contact_path(@contact), notice: "Reply sent to #{@contact.email}"
    else
      render 'admin/contacts/reply_email', layout: 'active_admin'
    end
  end

  # SHOW BUTTON FOR THE REPLY ACTION
  action_item :reply_email, only: :show do
    link_to 'Reply via Email', reply_email_admin_contact_path(resource)
  end
end
