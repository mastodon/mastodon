# frozen_string_literal: true

module NavigationHelper
  def navigation_label(icon, text)
    safe_join([material_symbol(icon), text])
  end

  def navigation_self_destruct?
    @navigation_self_destruct ||= SelfDestructHelper.self_destruct?
  end

  def settings_navigation_available?
    current_user.functional? && !navigation_self_destruct?
  end
end
