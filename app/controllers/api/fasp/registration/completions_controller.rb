# frozen_string_literal: true

# This is not a FASP API that requires a connected FASP, so it inherits
# directly from ApplicationController
class Api::Fasp::Registration::CompletionsController < ApplicationController
  before_action :set_provider

  def show
    redirect_to new_admin_fasp_provider_registration_path(@provider)
  end

  private

  def set_provider
    return not_found if params[:return_id].blank?

    @provider = Fasp::Provider.find_signed!(params[:return_id], purpose: :reg)
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    not_found
  end
end
