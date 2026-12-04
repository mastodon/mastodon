# frozen_string_literal: true

class RobotsController < ActionController::Base # rubocop:disable Rails/ApplicationController
  DEFAULT_ROBOTS = Rails.root.join('config', 'templates', 'robots.txt').read

  def show
    expires_in 1.month, public: true
    render plain: robots
  end

  private

  def robots
    if Setting.override_robots
      Setting.custom_robots
    else
      DEFAULT_ROBOTS
    end
  end
end
