# frozen_string_literal: true

class AddRegistrationURLToFaspProviders < ActiveRecord::Migration[8.1]
  def change
    add_column :fasp_providers, :registration_url, :string
  end
end
