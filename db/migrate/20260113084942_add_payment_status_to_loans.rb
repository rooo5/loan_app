class AddPaymentStatusToLoans < ActiveRecord::Migration[7.2]
  def change
    add_column :loans, :payment_status, :string
  end
end
