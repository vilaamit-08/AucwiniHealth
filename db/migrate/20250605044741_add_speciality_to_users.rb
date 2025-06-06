class AddSpecialityToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :speciality, :integer
    add_column :users, :custom_speciality, :text, array: true, default: []
  end
end
