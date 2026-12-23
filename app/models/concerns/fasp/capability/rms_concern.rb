# frozen_string_literal: true

module Fasp::Capability::RmsConcern
  extend ActiveSupport::Concern

  included do
    set_callback :enable, :after, :fetch_rms_settings
    set_callback :disable, :after, :clear_rms_settings
  end

  private

  def fetch_rms_settings
    response = Fasp::Request.new(fasp_provider).get('/rms/v0/namespace')
    settings['namespace'] = response['namespace']
  end

  def clear_rms_settings
    settings['namespace'] = nil
  end
end
