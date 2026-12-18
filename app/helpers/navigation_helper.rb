# frozen_string_literal: true

module NavigationHelper
  def navigation_label(icon, text)
    safe_join([material_symbol(icon), text])
  end

  def software_updates_navigation_label
    if SoftwareUpdate.urgent_pending?
      navigation_label('report', t('admin.critical_update_pending'))
    else
      navigation_label('system_update_alt', t('admin.update_available'))
    end
  end

  def software_updates_navigation_class
    'warning' if SoftwareUpdate.urgent_pending? || SoftwareDeprecation.current&.unsupported?
  end

  def software_updates_navigation_visible?
    SoftwareUpdate.check_enabled? && current_user.can?(:view_devops) && SoftwareUpdate.pending?
  end
end
