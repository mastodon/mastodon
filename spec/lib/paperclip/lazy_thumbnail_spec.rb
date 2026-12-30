# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Paperclip::LazyThumbnail, :attachment_processing do
  describe 'quality of the saved image' do
    before { allow(Vips::Operation).to receive(:call).and_call_original }

    { '600x400.jpeg' => 'VipsForeignSaveJpegFile', '600x400.webp' => 'VipsForeignSaveWebpFile' }.each do |fixture, saver|
      context "when #{fixture} is uploaded" do
        it 'saves the original and the thumbnail with a quality of 90' do
          Fabricate(:media_attachment, file: attachment_fixture(fixture))

          expect(Vips::Operation)
            .to have_received(:call).with(saver, anything, hash_including(Q: 90), any_args).twice
        end
      end
    end
  end
end
