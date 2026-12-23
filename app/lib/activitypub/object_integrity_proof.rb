# frozen_string_literal: true

# This is an implementation of https://codeberg.org/fediverse/fep/src/branch/main/fep/8b32/fep-8b32.md
class ActivityPub::ObjectIntegrityProof
  include JsonLdHelper

  SUPPORTED_KEY_TYPES = %w(ed25519 ml-dsa-44).freeze
  SUPPORTED_CRYPTOSUITES = %w(eddsa-jcs-2022 mldsa44-jcs-2024).freeze

  VerificationResult = Struct.new(:actor, :verified_document)

  def initialize(json)
    @json = json
  end

  def verify!(proof_purpose: 'assertionMethod')
    return unless @json.is_a?(Hash) && @json['proof'].is_a?(Hash)

    proof = @json['proof']
    return unless proof['type'] == 'DataIntegrityProof' && proof['verificationMethod'].present? && proof['proofPurpose'] == proof_purpose

    return if proof['expires']&.to_datetime&.past?

    cryptosuite = proof['cryptosuite']
    key_uri = proof['verificationMethod']

    return unless SUPPORTED_CRYPTOSUITES.include?(cryptosuite) && proof['proofValue'].present?

    keypair = Keypair.from_keyid(key_uri)
    keypair = ActivityPub::FetchRemoteKeyService.new.call(key_uri) if keypair&.public_key.blank?
    return if keypair.nil? || !keypair.usable?

    case cryptosuite
    when 'eddsa-jcs-2022'
      return if keypair.type != 'ed25519'

      verified_document = ActivityPub::ObjectIntegrityProof.verify_eddsa_jcs_2022(@json, keypair.keypair)
    when 'mldsa44-jcs-2024'
      return if keypair.type != 'ml-dsa-44'

      verified_document = ActivityPub::ObjectIntegrityProof.verify_mldsa44_jcs_2024(@json, keypair.keypair)
    end

    VerificationResult.new(actor: keypair.actor, verified_document: verified_document) if verified_document
  rescue Multibase::Error, OpenSSL::PKey::PKeyError
    nil
  end

  def sign!(creator, sign_with: nil, expires_in: 2.days)
    keypair = sign_with.presence || creator.keypair(type: %w(ed25519 ml-dsa-44))

    # Mastodon's context is either an array or a single URL
    context_with_security = Array(@json['@context'])
    context_with_security << 'https://w3id.org/security/data-integrity/v2'
    context_with_security.uniq!
    context_with_security = context_with_security.first if context_with_security.size == 1

    json = @json.merge('@context' => context_with_security)

    case keypair.type
    when 'ed25519'
      ActivityPub::ObjectIntegrityProof.sign_jcs('eddsa-jcs-2022', json, keypair.full_uri, keypair.keypair, expires_in:)
    when 'ml-dsa-44'
      ActivityPub::ObjectIntegrityProof.sign_jcs('mldsa44-jcs-2024', json, keypair.full_uri, keypair.keypair, expires_in:)
    end
  end

  # https://www.w3.org/TR/vc-di-eddsa/#verify-proof-eddsa-jcs-2022
  def self.verify_eddsa_jcs_2022(document, keypair) # rubocop:disable Naming/VariableNumber
    unsecured_document = document.without('proof')
    proof_options = document['proof'].without('proofValue')
    proof_bytes = Multibase.decode(document['proof']['proofValue'])

    if proof_options['@context'].present?
      return unless unsecured_document['@context'].is_a?(Array)
      return unless unsecured_document['@context'][...proof_options['@context'].length] == proof_options['@context']

      # Step 4.2. from the aforementioned algorithm, it's useful when multiple signatures exist and
      # vocabulary necessary to the cryptosuite had to be added on top of the to-be-signed document
      unsecured_document['@context'] = proof_options['@context']
    end

    transformed_data = unsecured_document.to_json_c14n
    proof_config = proof_options.to_json_c14n

    to_be_verified = Digest::SHA256.digest(proof_config) + Digest::SHA256.digest(transformed_data)

    unsecured_document if keypair.verify(nil, proof_bytes, to_be_verified)
  end

  def self.sign_jcs(cryptosuite, unsecured_document, keyid, keypair, expires_in: 2.days)
    proof_options = {
      type: 'DataIntegrityProof',
      cryptosuite: cryptosuite,
      verificationMethod: keyid,
      proofPurpose: 'assertionMethod',
      created: Time.now.utc.iso8601,
      '@context': unsecured_document['@context'],
      expires: expires_in.from_now.utc.iso8601,
    }.stringify_keys

    transformed_data = unsecured_document.to_json_c14n
    proof_config = proof_options.to_json_c14n
    hash_data = Digest::SHA256.digest(proof_config) + Digest::SHA256.digest(transformed_data)
    proof_value = Multibase.encode(keypair.sign(nil, hash_data))

    unsecured_document.merge('proof' => proof_options.merge('proofValue' => proof_value))
  end

  # https://www.w3.org/TR/2026/WD-vc-di-quantum-resistant-1.0-20260616/#verify-proof-ml-dsa
  def self.verify_mldsa44_jcs_2024(document, keypair) # rubocop:disable Naming/VariableNumber
    unsecured_document = document.without('proof')
    proof_options = document['proof'].without('proofValue')
    proof_bytes = Multibase.decode(document['proof']['proofValue'])

    # This is inconsistent with eddsa-jcs-2022 but described in https://www.w3.org/TR/2026/WD-vc-di-quantum-resistant-1.0-20260616/#ProofConfigurationAlg
    proof_options['@context'] = unsecured_document['@context']

    transformed_data = unsecured_document.to_json_c14n
    proof_config = proof_options.to_json_c14n

    to_be_verified = Digest::SHA256.digest(proof_config) + Digest::SHA256.digest(transformed_data)

    unsecured_document if keypair.verify(nil, proof_bytes, to_be_verified)
  end
end
