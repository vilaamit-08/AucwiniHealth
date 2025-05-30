ActiveAdmin.register User do
  permit_params :name, :email, :username, :password, :password_confirmation, :role_id, :location, :age, :specialties, :city, :state, :country, :address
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
    column :name
    column :email
    column :username
    column :role
    column :created_at
    actions
  end

  form do |f|
    f.inputs do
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
  end
end
