# frozen_string_literal: true

class AddStatusForeignKeyToPreviewCardsStatuses < ActiveRecord::Migration[8.1]
  def change
    add_foreign_key :preview_cards_statuses, :statuses, on_delete: :cascade, validate: false
  end
end
