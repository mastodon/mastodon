# frozen_string_literal: true

class Settings::FeaturedTagsController < Settings::BaseController
  def index
    redirect_to edit_profile_path
  end
end
