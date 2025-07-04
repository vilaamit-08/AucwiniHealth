ActiveAdmin.register User do
  permit_params :name, :email, :username, :password, :password_confirmation, :role_id, :location, :age, :specialties, :city, :state, :country, :address, :image
  scope :all, default: true
  scope :doctors do |users|
    role = Role.find_by(name: 'doctor')
    users.where(role_id: role.id) if role
  end
  scope :patients do |users|
    role = Role.find_by(name: 'patient')
    users.where(role_id: role.id) if role
  end

  # Filters
  filter :role
  filter :name
  filter :email
  filter :username

  index do
    selectable_column
    id_column
    column :image do |user|
      if user.image.attached?
        image_tag url_for(user.image), size: "50x50"
      else
        status_tag "No Image"
      end
    end
    column :name
    column :email
    column :username
    column :role
    column :created_at
    actions
  end

  form do |f|
    f.inputs do
      f.input :image, as: :file, hint: f.object.image.attached? ? image_tag(url_for(f.object.image), size: "100x100") : content_tag(:span, "No image Yet")
      f.input :name
      f.input :username
      f.input :email
      f.input :password
      f.input :password_confirmation
      f.input :role, as: :select, collection: Role.all.collect { |r| [r.name, r.id] }
      f.input :location
      f.input :age
      f.input :specialties
      f.input :city, as: :string
      f.input :state, as: :string
      f.input :country, as: :string
      f.input :address
    end
    f.actions
  end

  show do
    attributes_table do
      row :image do |user|
        if user.image.attached?
          image_tag url_for(user.image), size: "150x150"
        else
          "No image"
        end
      end
      row :id
      row :name
      row :username
      row :email
      row :role
      row :location
      row :age
      row :specialties
      row :city
      row :state
      row :country
      row :address
      row :created_at
      row :updated_at
    end

    panel "Appointments" do
      table_for user.doctor_appointments + user.patient_appointments do
        column :id
        column :doctor
        column :patient
        column :start_time
        column :end_time
        column :created_at
        column :updated_at
        # column "Actions" do |appointment|
        #   link_to "View", admin_appointment_path(appointment)
        # end
      end
    end
  end

end
