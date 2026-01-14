class AddCustomerStatusToLoans < ActiveRecord::Migration[7.2]
  def change
    add_column :loans, :customer_status, :string
  end
end
