# frozen_string_literal: true

# == Schema Information
#
# Table name: fasp_remotely_stored_media
#
#  id                :bigint(8)        not null, primary key
#  content_type      :string           not null
#  height            :integer
#  remote_identifier :string           not null
#  url               :string           not null
#  width             :integer
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  fasp_provider_id  :bigint(8)        not null
#
class Fasp::RemotelyStoredMedium < ApplicationRecord
  belongs_to :fasp_provider, class_name: 'Fasp::Provider'

  validates :url, presence: true, url: true
  validates :content_type, presence: true
  validates :remote_identifier, presence: true
  validates :width, numericality: { only_integer: true, greater_than: 0, allow_nil: true }
  validates :height, numericality: { only_integer: true, greater_than: 0, allow_nil: true }

  def self.request_storage(object_uri, media_urls)
    Fasp::Provider.with_capability('rms').each do |provider|
      Fasp::Request.new(provider).post('/rms/v0/media/batch', body: {
        activitypubId: object_uri,
        urls: media_urls,
      })
    end
  end

  def url_on_provider(width: nil)
    url_prefix = fasp_provider.url("/rms/v0/p/#{fasp_provider.rms_namespace}/#{remote_identifier}")
    if width
      "#{url_prefix}/#{sign(url_prefix)}/r/image#{extension}?wh=#{width}"
    else
      "#{url_prefix}/#{sign(url_prefix)}#{extension}"
    end
  end

  private

  def sign(url)
    digest = Digest::SHA256.digest(url)
    Base64.urlsafe_encode64(fasp_provider.server_private_key.sign(nil, digest))
  end

  def extension
    Rack::Mime::MIME_TYPES.key(content_type)
  end
end
