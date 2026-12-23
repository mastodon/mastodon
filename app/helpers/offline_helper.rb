# frozen_string_literal: true

module OfflineHelper
  LOGO_COUNT = 24
  LOGO_DELAY = (-180..-1)
  LOGO_DURATION = (16..48)
  LOGO_SIZE = (24..64)

  def offline_logo_styles
    Array.new(LOGO_COUNT) do
      <<~CSS.squish
        --delay: #{rand(LOGO_DELAY)}s;
        --size: #{rand(LOGO_SIZE)}px;
        --x-duration: #{rand(LOGO_DURATION)}s;
        --y-duration: #{rand(LOGO_DURATION)}s;
      CSS
    end
  end
end
