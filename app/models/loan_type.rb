class LoanType < ApplicationRecord
  validates :loan_type, presence: true, uniqueness: true
  validates :interest, presence: true, numericality: { greater_than_or_equal_to: 0 }

  enum :loan_type, { one_time_interest: "one_time_interest", daily_interest: "daily_interest" }

  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "id", "interest", "loan_type", "updated_at" ]
  end
end
