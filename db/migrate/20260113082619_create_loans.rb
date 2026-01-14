class CreateLoans < ActiveRecord::Migration[7.2]
  def change
    create_table :loans do |t|
      t.integer :amount
      t.integer :total_amount
      t.references :customer, null: false, foreign_key: true

      t.timestamps
    end
  end
end
