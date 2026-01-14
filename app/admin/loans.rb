ActiveAdmin.register Loan do
  # See permitted parameters documentation:
  # https://github.com/activeadmin/activeadmin/blob/master/docs/2-resource-customization.md#setting-up-strong-parameters
  #
  # Uncomment all parameters which should be permitted for assignment
  #
  permit_params :amount, :total_amount, :customer_id, :status, :admin_status, :payment_status, :customer_status
  #
  # or
  #
  # permit_params do
  #   permitted = [:amount, :total_amount, :customer_id, :status, :admin_status, :payment_status, :customer_status]
  #   permitted << :other if params[:action] == 'create' && current_user.admin?
  #   permitted
  # end

  actions :all, except: [ :new, :destroy ]

  member_action :reject, method: :patch do
    loan = Loan.find(params[:id])
    if loan.reject_by_admin_user!(current_admin_user)
      redirect_to resource_path(loan), notice: "Loan rejected successfully."
    else
      redirect_to resource_path(loan), alert: "Failed to reject loan. Please check logs for details."
    end
  end

  action_item :reject, only: :show do
    if resource.admin_status == "pending"
      link_to "Reject Loan", reject_admin_loan_path(resource), method: :patch
    end
  end

  member_action :approve, method: :patch do
    loan = Loan.find(params[:id])
    if loan.approve_by_admin_user!(current_admin_user)
      redirect_to resource_path(loan), notice: "Loan approved successfully."
    else
      redirect_to resource_path(loan), alert: "Failed to approve loan. Please check logs for details."
    end
  end

  action_item :approve, only: :show do
    if resource.admin_status == "pending" || resource.admin_status == "rejected"
      link_to "Approve Loan", approve_admin_loan_path(resource), method: :patch
    end
  end

  index do
    selectable_column
    id_column
    column :customer
    column :amount
    column :total_amount
    column :status
    column :admin_status
    column :customer_status
    column :payment_status
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :id
      row :customer
      row :amount
      row :total_amount
      row :status
      row :admin_status
      row :customer_status
      row :payment_status
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    if f.object.new_record?
      f.inputs do
        f.input :customer
        f.input :amount
        f.input :total_amount
        f.input :status, as: :select, collection: Loan.statuses.keys
        f.input :admin_status, as: :select, collection: Loan.admin_statuses.keys
        f.input :customer_status, as: :select, collection: Loan.customer_statuses.keys
        f.input :payment_status, as: :select, collection: Loan.payment_statuses.keys
      end
    else
      f.inputs do
        f.input :amount
        f.input :admin_status, as: :select, collection: Loan.admin_statuses.keys
      end
    end
    f.actions
  end

  controller do
    def update
      new_amount = loan_params[:amount].to_f

      if resource.amount.to_f != new_amount
        initial_interest = LoanType.find_by(loan_type: "one_time_interest")&.interest.to_f / 100

        resource.assign_attributes(
          amount: new_amount,
          total_amount: (new_amount * (1 + initial_interest)).round(2)
        )

        if resource.save
          redirect_to admin_loan_path(resource), notice: "Loan updated successfully with recalculated total amount."
        else
          render :edit, status: :unprocessable_entity
        end
      else
        super
      end
    end

    private

    def loan_params
      params.require(:loan).permit(:amount)
    end
  end
end
