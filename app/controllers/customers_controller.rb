class CustomersController < ApplicationController
  def index
    @customers = Customer.all

    if @customers.present?
      render json: @customers, status: :ok
    else
      render json: { message: "No Customers Found" }, status: 400
    end
  end

  def create
    @customer = Customer.new(customer_params)
    if @customer.save!
      render json: @customer, status: 201
    else
      render json: { error: @customer.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def customer_loans
    @customer = Customer.find_by(id: params[:id])

    if @customer.present? && @customer.loans.any?
      @customer_loans = @customer.loans
      render json: @customer_loans.as_json(include: :customer), status: :ok
    else
      render json: { message: "No Loans Found for this Customer" }, status: 404
    end
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :email, :phone_number)
  end
end
