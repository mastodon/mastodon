# frozen_string_literal: true

class DirectoryController < ApplicationController
  include WebAppControllerConcern

  before_action :require_enabled!

  def show
    expires_in(15.seconds, public: true, stale_while_revalidate: 30.seconds, stale_if_error: 1.day) unless user_signed_in?
  end

  private

  def require_enabled!
    not_found unless Setting.profile_directory
  end
end
