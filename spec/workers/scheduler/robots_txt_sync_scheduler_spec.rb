# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scheduler::RobotsTxtSyncScheduler do
  let(:worker) { described_class.new }
  let(:object) { double(put: nil) }
  let(:bucket) { double(object: object) }

  describe '#perform' do
    context 'without S3 storage' do
      it 'does nothing' do
        allow(MediaAttachment).to receive(:new)

        worker.perform

        expect(MediaAttachment).to_not have_received(:new)
      end
    end

    context 'with S3 storage' do
      before do
        allow(Paperclip::Attachment).to receive(:default_options).and_return(
          storage: :s3,
          s3_permissions: 'public-read',
          s3_credentials: { bucket: 'media-bucket' }
        )
        s3_interface = double
        allow(s3_interface).to receive(:bucket).with('media-bucket').and_return(bucket)
        allow(MediaAttachment).to receive(:new).and_return(instance_double(MediaAttachment, file: double(s3_interface: s3_interface)))
      end

      it 'uploads the default robots.txt' do
        Setting.override_robots = false

        worker.perform

        expect(object).to have_received(:put).with(body: RobotsController::DEFAULT_ROBOTS, content_type: 'text/plain', acl: 'public-read')
      end

      it 'uploads the custom robots.txt when overridden' do
        Setting.override_robots = true
        Setting.custom_robots = "User-agent: *\nDisallow: /"

        worker.perform

        expect(object).to have_received(:put).with(body: "User-agent: *\nDisallow: /", content_type: 'text/plain', acl: 'public-read')
      end
    end
  end
end
