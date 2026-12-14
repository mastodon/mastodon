# frozen_string_literal: true

class ActivityPub::Parser::MediaAttachmentParser
  include JsonLdHelper

  def initialize(json)
    @json = json
  end

  # @param [MediaAttachment] previous_record
  def significantly_changes?(previous_record)
    remote_url != previous_record.remote_url ||
      thumbnail_remote_url != previous_record.thumbnail_remote_url ||
      description != previous_record.description ||
      normalized_focus != previous_record.focus
  end

  def remote_url
    url = Addressable::URI.parse(url_to_href(@json['url']))&.normalize&.to_s
    url unless unsupported_uri_scheme?(url)
  rescue Addressable::URI::InvalidURIError
    nil
  end

  def thumbnail_remote_url
    url = Addressable::URI.parse(@json['icon'].is_a?(Hash) ? @json['icon']['url'] : @json['icon'])&.normalize&.to_s
    url unless unsupported_uri_scheme?(url)
  rescue Addressable::URI::InvalidURIError
    nil
  end

  def description
    str = first_lang_string(@json, 'summary').presence || first_lang_string(@json, 'name').presence
    str = str.strip[0...MediaAttachment::MAX_DESCRIPTION_HARD_LENGTH_LIMIT] if str.present?
    str
  end

  def focus
    @json['focalPoint']
  end

  # `MediaAttachment#focus` returns the stored point as an `"x,y"` string
  # (or nil), so normalize the incoming `focalPoint` the same way before
  # comparing. A removed focal point therefore counts as a change.
  def normalized_focus
    return if focus.blank?

    (focus.is_a?(Enumerable) ? focus : focus.split(',')).map(&:to_f).join(',')
  end

  def blurhash
    supported_blurhash? ? @json['blurhash'] : nil
  end

  def file_content_type
    @json['mediaType'] || url_to_media_type(@json['url'])
  end

  private

  def supported_blurhash?
    components = begin
      blurhash = @json['blurhash']

      Blurhash.components(blurhash) if blurhash.present? && /^[\w#$%*+,-.:;=?@\[\]^{|}~]+$/.match?(blurhash)
    end

    components.present? && components.none? { |comp| comp > 5 }
  end
end
