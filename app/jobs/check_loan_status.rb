class CheckLoanStatus
  @queue = :loan_status_queue

  def self.perform
    loans = Loan.where(payment_status: "unpaid")
    return unless loans.present?

    loans.find_each do |loan|
      minutes_unpaid = ((Time.now - loan.created_at) / 60).to_i
      days_unpaid = minutes_unpaid / 10
      next if days_unpaid < 1

      daily_interest_rate = LoanType.find_by(loan_type: "daily_interest").interest / 100.0
      interest = loan.amount * daily_interest_rate * days_unpaid
      loan.update(total_amount: loan.amount + interest)
    end
  end
end
