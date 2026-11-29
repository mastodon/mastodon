# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Paperclip::Attachment do
  let(:attachment) { Fabricate.build(:media_attachment, id: 123).file }
  let(:root_directory) { "system/test/#{ENV.fetch('TEST_ENV_NUMBER', '0')}" }

  it 'stores test attachments under the worker-specific root' do
    root_path = ENV.fetch('PAPERCLIP_ROOT_PATH', Rails.public_path.join(root_directory).to_s).gsub(':rails_root', Rails.root.to_s)

    expect(attachment.path)
      .to start_with("#{root_path}/media_attachments/files/")
  end

  it 'serves test attachments from the matching URL' do
    root_url = ENV.fetch('PAPERCLIP_ROOT_URL', "/#{root_directory}")

    expect(attachment.url)
      .to include("#{root_url}/media_attachments/files/")
  end
end
