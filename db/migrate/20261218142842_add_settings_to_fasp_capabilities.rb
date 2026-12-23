# frozen_string_literal: true

class AddSettingsToFaspCapabilities < ActiveRecord::Migration[8.1]
  def change
    add_column :fasp_capabilities, :settings, :jsonb, null: false, default: {}
  end
end
