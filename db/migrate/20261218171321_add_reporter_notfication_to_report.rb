# frozen_string_literal: true

class AddReporterNotficationToReport < ActiveRecord::Migration[8.1]
  def change
    add_column :reports, :reporter_notification_text, :text
  end
end
