# frozen_string_literal: true

class Admin::ModerationAction < Admin::BaseAction
  TYPES = %w(
    delete
    mark_as_sensitive
  ).freeze

  validates :report_id, presence: true

  attr_accessor :warning_preset_id,
                :notification_preset_id,
                :notification_text

  attribute :include_rule_violations, :boolean, default: true
  attribute :send_email_notification_to_reporter, :boolean, default: false

  # Whether to include statuses in the strike sent to the user
  attribute :include_statuses, :boolean, default: true
  alias include_statuses? include_statuses

  alias send_email_notification_to_reporter? send_email_notification_to_reporter

  private

  def status_ids
    report.status_ids
  end

  def statuses
    @statuses ||= Status.with_discarded.where(id: status_ids).reorder(nil)
  end

  def collections
    report.collections
  end

  def process_action!
    case type
    when 'delete'
      handle_delete!
    when 'mark_as_sensitive'
      handle_mark_as_sensitive!
    end
  end

  def handle_delete!
    statuses.each { |status| authorize([:admin, status], :destroy?) }
    collections.each { |collection| authorize([:admin, collection], :destroy?) }
    collect_all_reporters

    ApplicationRecord.transaction do
      delete_statuses!
      delete_collections!

      resolve_report!
      process_strike!(:delete_statuses)

      create_tombstones! unless target_account.local?
    end

    process_notification!
    process_reporter_notification!

    RemovalWorker.push_bulk(status_ids) { |status_id| [status_id, { 'preserve' => target_account.local?, 'immediate' => !target_account.local? }] }
  end

  def handle_mark_as_sensitive!
    collections.each { |collection| authorize([:admin, collection], :update?) }
    collect_all_reporters

    # Can't use a transaction here because UpdateStatusService queues
    # Sidekiq jobs
    mark_statuses_as_sensitive!
    mark_collections_as_sensitive!

    resolve_report!
    process_strike!(:mark_statuses_as_sensitive)
    process_notification!
    process_reporter_notification!
  end

  def delete_statuses!
    statuses.each do |status|
      status.discard_with_reblogs
      log_action(:destroy, status)
    end
  end

  def delete_collections!
    collections.each do |collection|
      collection.destroy!
      log_action(:destroy, collection)
    end
  end

  def create_tombstones!
    (statuses + collections).each { |record| Tombstone.find_or_create_by(uri: record.uri, account: target_account, by_moderator: true) }
  end

  def mark_statuses_as_sensitive!
    representative_account = Account.representative

    statuses.includes(:media_attachments, preview_cards_status: :preview_card).find_each do |status|
      next if status.discarded? || !(status.with_media? || status.with_preview_card?)

      authorize([:admin, status], :update?)

      if target_account.local?
        UpdateStatusService.new.call(status, representative_account.id, sensitive: true)
      else
        status.update(sensitive: true)
      end

      log_action(:update, status)
    end
  end

  def mark_collections_as_sensitive!
    collections.each do |collection|
      UpdateCollectionService.new.call(collection, sensitive: true)

      log_action(:update, collection)
    end
  end

  def resolve_report!
    report.resolve!(current_account)
    log_action(:resolve, report)
  end

  def target_account
    report.target_account
  end

  def text_for_warning
    [warning_preset&.text, text].compact.join("\n\n")
  end

  def text_for_reporter_notification
    [reporter_notification_preset&.text, notification_text].compact.join("\n\n")
  end

  def warning_preset
    @warning_preset ||= AccountWarningPreset.find(warning_preset_id) if warning_preset_id.present?
  end

  def reporter_notification_preset
    @reporter_notification_preset ||= AccountWarningPreset.find(notification_preset_id) if notification_preset_id.present?
  end

  def reports
    @reports ||= if type == 'none'
                   with_report? ? [report] : []
                 else
                   target_account.targeted_reports.unresolved
                 end
  end

  def collect_all_reporters
    @collect_all_reporters = reports.includes(account: :user).map(&:account).uniq
  end

  def process_reporter_notification!
    return unless send_email_notification_to_reporter?

    report.update(reporter_notification_text: text_for_reporter_notification)

    # accumulate all reporters from all reports
    reporting_accounts = @collect_all_reporters
    reporting_accounts.each do |account|
      UserMailer.report_action_notification(account.user, @report, target_account.pretty_acct).deliver_later!
      # how do notifications work? how can I test them?
      # LocalNotificationWorker.perform_async(report.account.id, @report.id, 'Report', '')
    end
  end
end
