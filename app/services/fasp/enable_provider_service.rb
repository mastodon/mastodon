# frozen_string_literal: true

class Fasp::EnableProviderService < BaseService
  include RoutingHelper

  def perform(provider)
    key = Fasp::Provider.create_keypair

    request_body = {
      baseUrl: api_fasp_root_url,
      faspId: provider.id.to_s,
      publicKey: Base64.strict_encode64(key.raw_public_key),
    }.to_json

    Request.new(:post, provider.url('/registration'), body: request_body)
      .add_headers('Accept' => 'application/json', 'Content-type' => 'application/json')
      .perform do |response|
        return handle_response(provider, key, response)
      end
  rescue *Mastodon::HTTP_CONNECTION_ERRORS
    false
  end

  private

  def handle_response(provider, key, response)
    parsed_body = JSON.parse(response.body_with_limit || '{}')
    case response.code
    when 201
      Fasp::Provider.transaction do
        provider.remote_identifier = parsed_body['serverId']
        provider.provider_public_key_base64 = parsed_body['publicKey']
        provider.server_private_key_pem = key.private_to_pem
        provider.state = :in_use
        provider.update_info!
      end

      return provider
    when 403
      provider.update!(registration_url: parsed_body['manualRegistration']) if parsed_body.is_a?(Hash) && parsed_body['manualRegistration']

      return provider
    end

    false
  end
end
