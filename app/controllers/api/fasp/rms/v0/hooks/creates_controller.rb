# frozen_string_literal: true

class Api::Fasp::Rms::V0::Hooks::CreatesController < Api::Fasp::BaseController
  def create
    data = params[:data]

    Fasp::RemotelyStoredMedium.create!(
      fasp_provider: current_provider,
      remote_identifier: data['id'],
      content_type: data['contentType'],
      url: data['originalUrl'],
      width: data['metadata']['width'],
      height: data['metadata']['height']
    )

    respond_to do |format|
      format.json { head 204 }
    end
  end
end
