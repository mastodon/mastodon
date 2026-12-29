# frozen_string_literal: true

class Scheduler::RobotsTxtS3SyncScheduler
  include Sidekiq::Worker

  sidekiq_options retry: 0

  def perform
    options = Paperclip::Attachment.default_options
    return unless options[:storage] == :s3

    acl = options[:s3_permissions].presence if options[:s3_permissions].is_a?(String)
    bucket = MediaAttachment.new.file.s3_interface.bucket(options[:s3_credentials][:bucket])
    bucket.object('robots.txt').put(body: robots, content_type: 'text/plain', acl: acl)
  end

  private

  def robots
    Setting.override_robots ? Setting.custom_robots : RobotsController::DEFAULT_ROBOTS
  end
end
