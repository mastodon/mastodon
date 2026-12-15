# frozen_string_literal: true

class ValidateStatusForeignKeyOnPreviewCardsStatuses < ActiveRecord::Migration[8.1]
  def change
    up_only do
      remove_orphaned_records
    end

    validate_foreign_key :preview_cards_statuses, :statuses
  end

  private

  def remove_orphaned_records
    safety_assured do
      execute <<~SQL.squish
        DELETE FROM preview_cards_statuses
        WHERE NOT EXISTS (
          SELECT 1 FROM statuses
          WHERE statuses.id = preview_cards_statuses.status_id
        )
      SQL
    end
  end
end
