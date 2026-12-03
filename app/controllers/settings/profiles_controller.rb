# frozen_string_literal: true

class Settings::ProfilesController < Settings::BaseController
  def show
    redirect_to edit_profile_path
  end
end
