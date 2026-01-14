class CreateInterestWallets < ActiveRecord::Migration[7.2]
  def change
    create_table :interest_wallets do |t|
      t.integer :amount
      t.references :admin_user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
