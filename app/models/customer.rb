class Customer < ApplicationRecord
  has_many :loans, dependent: :destroy
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :phone_number, presence: true
  validate :maximum_loan_amount_per_customer, on: :create

  private

  def maximum_loan_amount_per_customer
    self.loans.sum(:amount) <= 5000 || errors.add(:base, "Maximum loan amount per customer exceeded")
  end

  def self.ransackable_associations(auth_object = nil)
    [ "loans" ]
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "email", "id", "name", "phone_number", "updated_at" ]
  end
end
