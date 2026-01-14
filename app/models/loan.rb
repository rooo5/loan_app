class Loan < ApplicationRecord
  before_validation :set_loan_defaults
  belongs_to :customer
  belongs_to :approved_by_admin_user, class_name: "AdminUser", optional: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true
  enum admin_status: { approved: "approved", rejected: "rejected", pending: "pending" }, _prefix: true
  enum status: { approved: "approved", rejected: "rejected", pending: "pending" }, _prefix: true
  enum customer_status: { approved: "approved", rejected: "rejected", pending: "pending" }, _prefix: true
  enum payment_status: { unpaid: "unpaid", paid: "paid" }, _prefix: true

  def set_loan_defaults
    self.status ||= "pending"
    self.admin_status ||= "pending"
    self.customer_status ||= "pending"
    self.payment_status ||= "unpaid"
  end

  def reject_by_admin_user!(admin_user)
    raise "Loan already rejected" if admin_status == "rejected"

    ActiveRecord::Base.transaction do
      update!(admin_status: "rejected", approved_by_admin_user: admin_user)
      true
    rescue => e
      Rails.logger.error("Error rejecting loan: #{e.message}")
      false
    end
  end

  def approve_by_admin_user!(admin_user)
    raise "Loan already approved" if admin_status == "approved"

    ActiveRecord::Base.transaction do
      admin_user.lock!

      if admin_user.wallet < amount
        raise ActiveRecord::Rollback, "Insufficient wallet balance"
      end

      admin_user.update!(wallet: admin_user.wallet - amount)

      update!(admin_status: "approved", approved_by_admin_user: admin_user)
      true
    rescue => e
      Rails.logger.error("Error approving loan: #{e.message}")
      false
    end
  end

  private

  def self.ransackable_associations(auth_object = nil)
    [ "customer" ]
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "admin_status", "amount", "created_at", "customer_id", "customer_status", "id", "payment_status", "status", "total_amount", "updated_at", "approved_by_admin_user_id" ]
  end
end
