# frozen_string_literal: true

class AllowUnregisteredFasps < ActiveRecord::Migration[8.1]
  def change
    add_column :fasp_providers, :state, :integer, null: false, default: 0

    safety_assured do
      reversible do |direction|
        direction.up do
          execute 'UPDATE fasp_providers SET state = 1 WHERE confirmed = true'
        end
      end
    end

    change_column_null :fasp_providers, :provider_public_key_pem, true
    change_column_null :fasp_providers, :remote_identifier, true
    change_column_null :fasp_providers, :server_private_key_pem, true
  end
end
