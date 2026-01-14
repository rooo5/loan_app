class LoansController < ApplicationController
  def index
    @loans = Loan.all
    if @loans.present?
      render json: @loans, status: :ok
    else
      render json: { message: "No Loans Found" }, status: 404
    end
  end

  def new
    @loan = Loan.new
  end

  def by_email
    email = params[:email].to_s.strip
    @loans = []

    if email.blank?
      redirect_to new_loan_path, alert: "Please enter an email"
      return
    end

    customer = Customer.find_by(email: email)

    if customer.present?
      @loans = customer.loans.order(created_at: :desc)
    else
      @loans = []
      flash.now[:alert] = "No customer found with this email"
    end
  end

  def create
    loan_param = loan_params.to_h.symbolize_keys
    email = loan_param.delete(:email)&.to_s&.strip
    name = loan_param.delete(:name)&.to_s&.strip
    phone = loan_param.delete(:phone_number)&.to_s&.strip

    ActiveRecord::Base.transaction do
      customer = if loan_param[:customer_id].present?
                   Customer.find_by(id: loan_param[:customer_id])
      elsif email.present?
                   Customer.find_or_create_by(email: email) do |c|
                     c.name = name if name.present?
                     c.phone_number = phone if phone.present?
                   end
      elsif respond_to?(:current_customer) && current_customer.present?
                   current_customer
      end

      unless customer.present?
        respond_to do |format|
          format.html { redirect_back fallback_location: new_loan_path, alert: "Provide an email or select a customer." }
          format.json { render json: { errors: [ "Provide an email or select a customer." ] }, status: :unprocessable_entity }
        end
        raise ActiveRecord::Rollback
      end

      @loan = customer.loans.build(loan_param.except(:customer_id))

      initial_interest = LoanType.find_by(loan_type: "one_time_interest")&.interest.to_f / 100
      if @loan.amount.present?
        @loan.total_amount = (@loan.amount.to_f * (1 + initial_interest)).to_i
      end

      if @loan.save
        respond_to do |format|
          format.html { redirect_to loan_path(@loan), notice: "Loan Created Successfully" }
          format.json { render json: @loan, status: :created }
        end
      else
        respond_to do |format|
          format.html { render :new, status: :unprocessable_entity }
          format.json { render json: { errors: @loan.errors.full_messages }, status: :unprocessable_entity }
        end
        raise ActiveRecord::Rollback
      end
    end
  end

  def customer_accepts_loan
    process_customer_decision("approved")
  end

  def customer_rejects_loan
    process_customer_decision("rejected")
  end

  def customer_pays_loan
    process_customer_decision("paid")
  end

  def loan_details
    @loan = Loan.find_by(id: params[:id])
    if @loan.present?
      render json: @loan, status: :ok
    else
      render json: { message: "Loan Not Found" }, status: 404
    end
  end

  def process_customer_decision(decision)
    @loan = Loan.find_by(id: params[:id])

    unless @loan
      redirect_back fallback_location: loans_path, alert: "Loan not found"
      return
    end

    unless @loan.admin_status == "approved"
      redirect_back fallback_location: loans_path,
                    alert: "Loan must be approved by admin first"
      return
    end

    case decision
    when "approved"
      @loan.customer_status = "approved"
      @loan.status = "approved"
    when "rejected"
      @loan.customer_status = "rejected"
      @loan.status = "rejected"
      @loan.approved_by_admin_user.update(wallet: @loan.approved_by_admin_user.wallet + @loan.amount) if @loan.approved_by_admin_user.present?
    when "paid"
      @loan.payment_status = "paid"
      @loan.status = "approved"
      @loan.approved_by_admin_user.update(wallet: @loan.approved_by_admin_user.wallet + @loan.amount) if @loan.approved_by_admin_user.present?
      @loan.approved_by_admin_user.interest_wallet.amount += (@loan.total_amount - @loan.amount) if @loan.approved_by_admin_user.interest_wallet.present?
      @loan.approved_by_admin_user.interest_wallet.save if @loan.approved_by_admin_user.interest_wallet.present?
    else
      redirect_back fallback_location: loans_path, alert: "Invalid action"
      return
    end
    if @loan.save
      redirect_back fallback_location: loans_path,
                    notice: "Loan #{decision} successfully"
    else
      redirect_back fallback_location: loans_path,
                    alert: @loan.errors.full_messages.to_sentence
    end
  end

  private

  def loan_params
    params.require(:loan).permit(:amount, :customer_id, :email, :name, :phone_number, :total_amount, :note)
  end
end
