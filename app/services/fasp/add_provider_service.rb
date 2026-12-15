# frozen_string_literal: true

class Fasp::AddProviderService < BaseService
  PROTOCOL_RE = %r{^(https?)://}i

  def perform(hostname)
    protocol = protocol_for(hostname)
    hostname = hostname.gsub(PROTOCOL_RE, '')
    hostname, port = hostname.split(':')
    return false if hostname.include?("\n") || !hostname.split('.').all? { |h| h.match?(DomainValidator::ALLOWED_CHARACTERS_RE) }

    url = construct_url(hostname, protocol, port)
    Request.new(:get, url).add_headers('Accept' => 'application/json').perform do |response|
      return parse_response(response) if response.code == 200
    end

    false
  rescue Addressable::URI::InvalidURIError, *Mastodon::HTTP_CONNECTION_ERRORS
    false
  end

  private

  def protocol_for(hostname)
    matches = hostname.match(PROTOCOL_RE)
    matches ? matches[1].downcase : 'https'
  end

  def construct_url(hostname, protocol, port)
    url = Addressable::URI.new
    url.hostname = hostname
    url.port = port if port
    url.scheme = protocol
    url.path = '/.well-known/host-meta.json'
    url
  end

  def parse_response(response)
    parsed_body = JSON.parse(response.body_with_limit)
    return false unless parsed_body.is_a?(Hash) && parsed_body['links'].is_a?(Array)

    base_url = parsed_body['links'].find { |l| l['rel'] == 'https://fasp.dev/ns#baseUrl' }
    return false unless base_url

    registration = parsed_body['links'].find { |l| l['rel'] == 'https://fasp.dev/ns#manualRegistration' }

    Fasp::Provider.create!(
      base_url: base_url['href'],
      name: base_url.dig('titles', 'default'),
      registration_url: registration&.fetch('href', nil)
    )
  end
end
