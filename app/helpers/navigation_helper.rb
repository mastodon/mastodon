# frozen_string_literal: true

module NavigationHelper
  def navigation_label(icon, text)
    safe_join([material_symbol(icon), text])
  end
end
