# frozen_string_literal: true

class REST::AnnouncementSerializer < ActiveModel::Serializer
  include FormattingHelper

  attributes :id, :content, :starts_at, :ends_at, :all_day,
             :published_at, :updated_at, :reactions_allowed

  attribute :read, if: :current_user?

  has_many :mentions
  has_many :statuses, serializer: REST::StatusSerializer
  has_many :tags, serializer: REST::StatusSerializer::TagSerializer
  has_many :emojis, serializer: REST::CustomEmojiSerializer
  has_many :reactions, serializer: REST::ReactionSerializer

  def current_user?
    !current_user.nil?
  end

  def id
    object.id.to_s
  end

  def read
    if instance_options[:announcement_relationships]
      instance_options[:announcement_relationships].read_map[object.id] || false
    else
      object.announcement_mutes.exists?(account: current_user.account)
    end
  end

  def content
    linkify(object.text)
  end

  def reactions
    object.reactions(current_user&.account)
  end

  class AccountSerializer < ActiveModel::Serializer
    attributes :id, :username, :url, :acct

    def id
      object.id.to_s
    end

    def username
      object.pretty_username
    end

    def url
      ActivityPub::TagManager.instance.url_for(object)
    end

    def acct
      object.pretty_acct
    end
  end
end
