# frozen_string_literal: true

# [채팅] 이 서버(로컬)에 가입된 유저 전체 목록
# GET /api/v1/local_accounts
#
# 채팅 참가자 고르기 화면에서 "서버의 모든 유저"를 보여 주기 위해 만든 API.
# 로그인한 유저만 볼 수 있고, 아래 계정은 목록에서 뺀다.
#   - 승인/이메일 인증이 안 된 계정, 정지된 계정, 이사 간 계정, 추모 계정
#   - 서버 내부용 계정(instance actor)
#   - 내가 차단했거나 나를 차단한 계정 (not_excluded_by_account)
class Api::V1::LocalAccountsController < Api::BaseController
  # 소규모 커뮤니티 기준 최대 인원 (넘으면 이름순 앞쪽 500명까지만)
  MAX_ACCOUNTS = 500

  before_action -> { doorkeeper_authorize! :read, :'read:accounts' }
  before_action :require_user!

  def index
    # 주의: searchable 안에 "...OR 다른 서버 계정" 조건이 있어서,
    #       local(이 서버 계정만)은 반드시 그 뒤에 붙여야 다른 서버 계정이 섞이지 않는다.
    accounts = Account.searchable
      .local
      .without_instance_actor
      .without_memorial
      .not_excluded_by_account(current_account)
      .includes(:account_stat, user: :role)
      .order(:username)
      .limit(MAX_ACCOUNTS)

    render json: accounts, each_serializer: REST::AccountSerializer
  end
end
