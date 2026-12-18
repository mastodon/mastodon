# frozen_string_literal: true

class AnnouncementRelationshipsPresenter
  attr_reader :read_map

  def initialize(announcements, current_account_id = nil)
    @read_map = account_mute_map(announcements, current_account_id)
  end

  private

  def account_mute_map(announcements, current_account_id)
    return {} if current_account_id.nil?

    AnnouncementMute
      .where(announcement: announcements, account_id: current_account_id)
      .select(:announcement_id)
      .to_h { [it.announcement_id, true] }
  end
end
