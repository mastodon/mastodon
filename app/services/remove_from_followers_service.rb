# frozen_string_literal: true

class RemoveFromFollowersService < BaseService
  include Payloadable

  def call(source_account, target_accounts)
    source_account.passive_relationships.where(account_id: target_accounts).find_each do |follow|
      list_ids = follow.account.owned_lists.with_list_account(source_account).pluck(:list_id)

      follow.destroy

      create_notification(follow) if source_account.local? && !follow.account.local? && follow.account.activitypub?
      unmerge_from_home(follow)
      unmerge_from_lists(follow, list_ids)
    end
  end

  private

  def unmerge_from_home(follow)
    UnmergeWorker.perform_async(follow.target_account_id, follow.account_id, 'home')
  end

  def unmerge_from_lists(follow, list_ids)
    UnmergeWorker.push_bulk(list_ids) do |list_id|
      [follow.target_account_id, list_id, 'list']
    end
  end

  def create_notification(follow)
    ActivityPub::DeliveryWorker.perform_async(build_json(follow), follow.target_account_id, follow.account.inbox_url)
  end

  def build_json(follow)
    serialize_payload(follow, ActivityPub::RejectFollowSerializer).to_json
  end
end
