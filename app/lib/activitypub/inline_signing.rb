# frozen_string_literal: true

class ActivityPub::InlineSigning
  def self.sign!(payload, actor, sign_with: nil)
    payload = payload.with_indifferent_access

    keypairs = [sign_with] if sign_with.present?
    keypairs ||= actor.keypairs.usable.where(type: Rails.configuration.x.federation.inline_signing[:usable_algorithms]).to_a

    # We currently only support one signature per signature spec
    lds_keypair = keypairs.find(&:rsa?)
    oip_keypair = keypairs.find { |x| ActivityPub::ObjectIntegrityProof::SUPPORTED_KEY_TYPES.include?(x.type) }

    # LD-Signing happens *after* FEP-8b32 signing, but the `@context` *must* be set by then, so make sure we have
    # the LD-Signature security context if we're going to do LD-Signature
    if lds_keypair
      context_with_security = Array(payload[:@context])
      context_with_security << 'https://w3id.org/security/v1'
      context_with_security.uniq!
      context_with_security = context_with_security.first if context_with_security.size == 1
      payload = payload.merge(:@context => context_with_security)
    end

    payload = ActivityPub::ObjectIntegrityProof.new(payload).sign!(actor, sign_with: oip_keypair) if oip_keypair
    payload = ActivityPub::LinkedDataSignature.new(payload).sign!(actor, sign_with: lds_keypair) if lds_keypair

    payload
  end
end
