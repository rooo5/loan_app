class CreateLoanTypes < ActiveRecord::Migration[7.2]
  def change
    create_table :loan_types do |t|
      t.string :loan_type
      t.integer :interest

      t.timestamps
    end
  end
end
