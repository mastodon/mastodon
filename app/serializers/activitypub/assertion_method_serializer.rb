# frozen_string_literal: true

class ActivityPub::AssertionMethodSerializer < ActivityPub::Serializer
  context :controlled_identifiers

  attributes :id, :type, :controller, :public_key_multibase

  def id
    object.full_uri
  end

  def type
    'Multikey'
  end

  def controller
    ActivityPub::TagManager.instance.uri_for(object.account)
  end

  def public_key_multibase
    object.public_to_multibase
  end
end
