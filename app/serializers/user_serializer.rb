class UserSerializer < ActiveModel::Serializer
  attributes :id, :username, :name, :email, :password, :password_confirmation,
      :location, :age, :specialties, :city, :state, :country, :address, :role
end
