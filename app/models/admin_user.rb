class AdminUser < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable
  validates :wallet, numericality: { greater_than_or_equal_to: 0, only_integer: true }
  validate :collective_loan_limit_validation
  has_one :interest_wallet, dependent: :destroy
  before_validation :set_default_wallet, on: :create
  after_create :create_interest_wallet

  def set_default_wallet
    self.wallet ||= 100000
  end

  def create_interest_wallet
    InterestWallet.create(admin_user: self, amount: 0)
  end

  private

  def maximum_loan_limit_validation
    if wallet > 100000
      errors.add(:wallet, "Wallet amount cannot exceed 100,000")
    end
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "created_at", "email", "encrypted_password", "id", "id_value", "remember_created_at", "reset_password_sent_at", "reset_password_token", "updated_at", "wallet" ]
  end

  def collective_loan_limit_validation
    total_loans = Loan.where(approved_by_admin_user_id: id).sum(:amount)
    if total_loans > 100000
      errors.add(:wallet, "Total approved loans cannot exceed 100,000 per admin user")
    end
  end
end
