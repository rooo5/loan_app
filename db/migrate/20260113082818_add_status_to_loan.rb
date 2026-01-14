class AddStatusToLoan < ActiveRecord::Migration[7.2]
  def change
    add_column :loans, :status, :string
  end
end
