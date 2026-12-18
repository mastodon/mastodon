# frozen_string_literal: true

class CreateFaspRemotelyStoredMedia < ActiveRecord::Migration[8.1]
  def change
    create_table :fasp_remotely_stored_media do |t|
      t.references :fasp_provider, null: false, foreign_key: true
      t.string :remote_identifier, null: false
      t.string :url, null: false, index: true
      t.string :content_type, null: false
      t.integer :width
      t.integer :height

      t.timestamps
    end
  end
end
