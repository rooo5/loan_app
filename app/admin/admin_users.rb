ActiveAdmin.register AdminUser do
  permit_params :email, :password, :password_confirmation, :wallet

  index do
    selectable_column
    id_column
    column :email
    column :wallet
    if current_admin_user.interest_wallet.present?
      column :interest_wallet do |admin_user|
        admin_user.interest_wallet.amount
      end
    end
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :id
      row :email
      row :wallet
      row :created_at
    end
  end

  filter :email
  filter :wallet
  filter :created_at

  form do |f|
    if f.object.new_record?
      f.inputs do
        f.input :email
        f.input :password
        f.input :password_confirmation
        f.input :wallet, label: "Wallet Amount", as: :number, input_html: { step: 1 }
      end
    else
      f.inputs do
        f.input :email
        f.input :wallet, label: "Wallet Amount", as: :number, input_html: { step: 1 }
      end
    end
    f.actions
  end
end
