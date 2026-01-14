ActiveAdmin.register LoanType do
  # See permitted parameters documentation:
  # https://github.com/activeadmin/activeadmin/blob/master/docs/2-resource-customization.md#setting-up-strong-parameters
  #
  # Uncomment all parameters which should be permitted for assignment
  #
  permit_params :loan_type, :interest
  #
  # or
  #
  # permit_params do
  #   permitted = [:loan_type, :interest]
  #   permitted << :other if params[:action] == 'create' && current_user.admin?
  #   permitted
  # end
  index do
    selectable_column
    id_column
    column :loan_type
    column :interest
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :id
      row :loan_type
      row :interest
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs do
      f.input :loan_type, as: :select, collection: LoanType.loan_types.keys
      f.input :interest
    end
    f.actions
  end
end
