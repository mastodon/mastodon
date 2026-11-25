# frozen_string_literal: true

class ModerationSubscriptions::FiresSyncService < BaseService
  FIRES_SIZE_LIMIT = 10.megabytes

  def call(subscription)
    @subscription = subscription
    return false unless @subscription.type == 'fires'

    @metadata = fetch_dataset
    return false if @metadata.nil?

    # TODO: handle resuming from known changeset
    process_snapshot!
  end

  private

  # https://fires.fedimod.org/reference/protocol/data-model/datasets.html
  def fetch_dataset
    Request.new(:get, @subscription.url).add_headers('Accept' => 'application/json').perform do |res|
      return false unless res.code == 200

      data = JSON.parse(res.body_with_limit)
      return false unless data.is_a?(Hash)

      # TODO: sanity check context?

      return data
    end
  rescue JSON::ParserError, *Mastodon::HTTP_CONNECTION_ERRORS => e
    Rails.logger.warn "Failed fetching FIRES metadata for #{@subscription.url}: #{e}"

    nil
  end

  def process_snapshot!
    # TODO: FIRES snapshots can be huge, can we stream the response?

    # TODO: using our `collection_items` helper is tempting but:
    # - it does not currently allow passing a higher body limit
    # - it checks for ActivityPub-specific content types, which FIRES does not return
    Request.new(:get, @metadata['endpoints']['snapshot']).add_headers('Accept' => 'application/json').perform do |res|
      return false unless res.code == 200

      data = JSON.parse(res.body_with_limit(FIRES_SIZE_LIMIT))
      return false unless data.is_a?(Hash)

      # TODO: sanity checks?
      # `changes` may lead to next changes? it's not properly documented

      advisories = []

      data['orderedItems'].each do |item|
        entry = process_entry(item)
        next if entry.nil?

        # As a snapshot has only one item per entity, a `retraction` does not mean much and can be ignored,
        # but that is not the case for the `changes` endpoint
        advisories << entry if entry[:type] != 'retraction' && compatible_action?(entry[:action])
      end

      synchronize_advisories(@subscription, advisories)
    end

    true
  rescue *Mastodon::HTTP_CONNECTION_ERRORS => e
    Rails.logger.warn "Failed syncing from FIRES snapshot #{@subscription.url}: #{e}"

    false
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
