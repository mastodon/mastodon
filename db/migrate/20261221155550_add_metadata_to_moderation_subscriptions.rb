# frozen_string_literal: true

class AddMetadataToModerationSubscriptions < ActiveRecord::Migration[8.1]
  def change
    add_column :moderation_subscriptions, :metadata, :jsonb, null: true, default: nil
  end
end
