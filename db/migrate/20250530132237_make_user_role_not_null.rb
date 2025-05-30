class MakeUserRoleNotNull < ActiveRecord::Migration[7.1]
  def change
    add_reference :users, :role, foreign_key: true # allow NULLs for now
  end
end
