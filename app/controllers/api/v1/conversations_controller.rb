# frozen_string_literal: true

class Api::V1::ConversationsController < Api::BaseController
  LIMIT = 20
  MAX_NAME_LENGTH = 50 # [채팅] 방 이름 최대 글자 수

  before_action -> { doorkeeper_authorize! :read, :'read:statuses' }, only: :index
  before_action -> { doorkeeper_authorize! :write, :'write:conversations' }, except: :index
  before_action :require_user!
  before_action :set_conversation, except: :index
  # [채팅] 방 이름 변경은 관리자만
  before_action :require_chat_admin!, only: :update
  after_action :insert_pagination_headers, only: :index

  def index
    @conversations = paginated_conversations
    render json: @conversations, each_serializer: REST::ConversationSerializer, relationships: StatusRelationshipsPresenter.new(@conversations.map(&:last_status), current_user&.account_id)
  end

  def read
    @conversation.update!(unread: false)
    render json: @conversation, serializer: REST::ConversationSerializer
  end

  def unread
    @conversation.update!(unread: true)
    render json: @conversation, serializer: REST::ConversationSerializer
  end

  # [채팅] 채팅방 이름 변경 (관리자 전용)
  # PUT /api/v1/conversations/:id  { name: "방 이름" }
  # 빈 문자열을 보내면 이름이 지워지고, 화면은 참가자 이름으로 돌아간다.
  def update
    name = params[:name].to_s.strip.presence&.first(MAX_NAME_LENGTH)
    @conversation.conversation.update!(name: name)
    render json: @conversation, serializer: REST::ConversationSerializer
  end

  def destroy
    @conversation.destroy!
    render_empty
  end

  private

  # [채팅] 관리자(역할에 "관리자" 권한이 있는 계정)가 아니면 403 거부
  def require_chat_admin!
    forbidden unless current_user.role.administrator?
  end

  def set_conversation
    @conversation = AccountConversation.where(account: current_account).find(params[:id])
  end

  def paginated_conversations
    AccountConversation.where(account: current_account)
      .includes(
        :conversation, # [채팅] 방 이름을 함께 불러오기 (쿼리 반복 방지)
        account: [:account_stat, user: :role],
        last_status: [
          :media_attachments,
          :status_stat,
          :tags,
          {
            preview_cards_status: { preview_card: { author_account: [:account_stat, user: :role] } },
            active_mentions: :account,
            account: [:account_stat, user: :role],
          },
        ]
      )
      .to_a_paginated_by_id(limit_param(LIMIT), params_slice(:max_id, :since_id, :min_id))
  end

  def next_path
    api_v1_conversations_url pagination_params(max_id: pagination_max_id) if records_continue?
  end

  def prev_path
    api_v1_conversations_url pagination_params(min_id: pagination_since_id) unless @conversations.empty?
  end

  def pagination_max_id
    @conversations.last.last_status_id
  end

  def pagination_since_id
    @conversations.first.last_status_id
  end

  def records_continue?
    @conversations.size == limit_param(LIMIT)
  end
end
