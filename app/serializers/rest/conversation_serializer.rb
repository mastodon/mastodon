# frozen_string_literal: true

class REST::ConversationSerializer < ActiveModel::Serializer
  attributes :id, :unread, :name # [채팅] name = 채팅방 이름 (없으면 null)

  has_many :participant_accounts, key: :accounts, serializer: REST::AccountSerializer
  has_one :last_status, serializer: REST::StatusSerializer

  def id
    object.id.to_s
  end

  # [채팅] 방 이름은 참가자 모두가 공유하는 Conversation 에 저장되어 있다
  def name
    object.conversation&.name
  end
end
