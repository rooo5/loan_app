class AddAdminStatusToLoans < ActiveRecord::Migration[7.2]
  def change
    add_column :loans, :admin_status, :string
  end
end
