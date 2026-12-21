# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Account::Header do
  describe 'removing the header' do
    let(:account) { Fabricate(:account, header: attachment_fixture('attachment.jpg'), header_description: 'A sunset') }

    it 'clears the header description' do
      expect { account.update!(header: nil) }
        .to change { account.reload.header_description }.from('A sunset').to('')
    end
  end

  describe 'base64-encoded files', :attachment_processing do
    let(:base64_attachment) { "data:image/jpeg;base64,#{Base64.encode64(attachment_fixture('attachment.jpg').read)}" }
    let(:account) { Fabricate(:account, header: base64_attachment) }

    it 'saves header and assigns file name', :aggregate_failures do
      expect(account.persisted?).to be true
      expect(account.header).to_not be_nil
      expect(account.header_file_name).to_not be_blank
    end

    it 'saves a new header under a different file name' do
      previous_file_name = account.header_file_name
      account.update(header: base64_attachment)
      expect(account.header_file_name).to_not eq previous_file_name
    end
  end
end
