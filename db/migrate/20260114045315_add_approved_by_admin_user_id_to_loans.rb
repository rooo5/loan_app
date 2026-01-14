class AddApprovedByAdminUserIdToLoans < ActiveRecord::Migration[7.2]
  def change
    add_column :loans, :approved_by_admin_user_id, :integer
  end
end
