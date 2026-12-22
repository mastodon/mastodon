# frozen_string_literal: true

class ModerationSubscriptions::FiresSyncService < BaseService
  include JsonLdHelper

  FIRES_SIZE_LIMIT = 10.megabytes

  def call(subscription)
    @subscription = subscription
    return false unless @subscription.type == 'fires'

    @metadata = fetch_dataset
    return false if @metadata.nil?

    # TODO: handle resuming from known changeset
    # not supported for now because of https://codeberg.org/oliphant/pelago/issues/51
    process_snapshot!
  end

  private

  # https://fires.fedimod.org/reference/protocol/data-model/datasets.html
  def fetch_dataset
    Request.new(:get, @subscription.url).add_headers('Accept' => 'application/json').perform do |res|
      return nil unless res.code == 200

      data = JSON.parse(res.body_with_limit)
      return nil unless data.is_a?(Hash)

      # TODO: sanity check context?

      return data
    end
  rescue JSON::ParserError, *Mastodon::HTTP_CONNECTION_ERRORS => e
    Rails.logger.warn "Failed fetching FIRES metadata for #{@subscription.url}: #{e}"

    nil
  end

  def process_snapshot!
    # TODO: FIRES snapshots can be huge, can we stream the response?

    advisories = []

    snapshot_collection = fetch_resource_without_id_validation(@metadata['endpoints']['snapshot'], skip_content_type_check: true, body_limit: FIRES_SIZE_LIMIT)
    return false if snapshot_collection.blank?

    next_changes_url = snapshot_collection['changes']

    collection_items(snapshot_collection, max_pages: nil, skip_content_type_check: true, body_limit: FIRES_SIZE_LIMIT) do |items|
      items.each do |item|
        entry = process_entry(item)
        next if entry.nil?

        # As a snapshot has only one item per entity, a `retraction` does not mean much and can be ignored,
        # but that is not the case for the `changes` endpoint
        advisories << entry if entry[:type] != 'retraction' && compatible_action?(entry[:action])
      end

      nil
    end

    synchronize_advisories(@subscription, advisories)

    @subscription.update(next_changes_url:) if next_changes_url

    true
  rescue *Mastodon::HTTP_CONNECTION_ERRORS => e
    Rails.logger.warn "Failed syncing from FIRES snapshot #{@subscription.url}: #{e}"

    false
  end

  def process_changes!
    _, _, next_changes_url = collection_items(@subscription.next_changes_url, max_pages: nil, skip_content_type_check: true, body_limit: FIRES_SIZE_LIMIT) do |items|
      process_changes_batch!(items)
      nil
    end

    @subscription.update(next_changes_url:) if next_changes_url

    true
  rescue *Mastodon::HTTP_CONNECTION_ERRORS => e
    Rails.logger.warn "Failed syncing from FIRES changes #{@subscription.url}: #{e}"

    false
  end

  def process_changes_batch!(items)
    retractions = []
    advisories = {}

    items.each do |item|
      entry = process_entry(item)
      next if entry.nil?

      target = [entry[:target_type], entry[:target_key]]

      if entry[:type] == 'retraction'
        retractions << entry unless advisories.delete(target)
      elsif compatible_action?(entry[:action])
        advisories[target] = entry
      end
    end

    # Remove retracted advisories
    retractions.group_by { |advisory| advisory[:target_type] }.each do |target_type, retractions|
      @subscription.advisories.where(target_type:).where(target_key: retractions.pluck(:target_key)).delete_all
    end

    # Add new advisories
    ModerationSubscriptionAdvisory.upsert_all(
      advisories.values,
      unique_by: [:target_type, :target_key, :moderation_subscription_id]
    )

    @subscription.touch(:last_synced_at)
  end

  def process_entry(json)
    case json['entityKind']
    when 'domain'
      process_domain_entry(json)
    else
      Rails.logger.debug { "Unsupported FIRES entityKind: #{json['entityKind']}" }

      nil
    end
  end

  def process_domain_entry(json)
    domain = TagManager.instance.normalize_domain(json['entityKey'])

    # TODO: labels

    case json['type']
    when 'Recommendation'
      {
        target_type: 'domain',
        target_key: domain,
        moderation_subscription_id: @subscription.id,
        action: action_from_entry(json),
      }
    when 'Retraction', 'Tombstone'
      {
        target_type: 'domain',
        target_key: domain,
        type: 'retraction',
      }
    else
      Rails.logger.debug { "Unsupported FIRES change type: #{json['type']}" }

      nil
    end
  end

  def action_from_entry(json)
    case json['recommendedPolicy']
    when 'accept'
      'accept'
    when 'filter'
      # TODO: look into `json['recommendedFilters']` to disambiguate?
      # FIRES suggest a lot of possible filters, which Mastodon does not support,
      # but maybe there are combinations that should be closer to no-op than 'limit'
      'limit'
    when 'reject', 'drop'
      # The difference between `reject` and `drop` in FIRES does not make a whole lot of sense
      # and is not supported by Mastodon
      'reject'
    else
      Rails.logger.debug { "Unsupported FIRES policy: #{json['recommendedPolicy']}" }
    end
  end

  def compatible_action?(action)
    case action
    when 'accept'
      @subscription.list_action != 'reject'
    when 'limit', 'reject'
      @subscription.list_action != 'accept'
    end
  end

  # TODO: refactor
  def synchronize_advisories(subscription, advisories)
    ModerationSubscriptionAdvisory.upsert_all(
      advisories,
      unique_by: [:target_type, :target_key, :moderation_subscription_id]
    )

    ModerationSubscriptionAdvisory::TARGET_TYPES.each do |target_type|
      subscription.advisories.where(target_type: target_type).where.not(target_key: advisories.filter_map { |advisory| advisory[:target_key] if advisory[:target_type] == target_type }).delete_all
    end

    subscription.touch(:last_synced_at)

    true
  end
end
