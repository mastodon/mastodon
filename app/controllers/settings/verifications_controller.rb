# frozen_string_literal: true

class Settings::VerificationsController < Settings::BaseController
  before_action :set_account
  before_action :set_verified_links

  def show; end

  private

  def set_account
    @account = current_account
  end

  def set_verified_links
    @verified_links = @account.fields.select(&:verified?)
  end
end
