/**
 * [채팅] 채팅 페이지에서 쓰는 서버 요청 모음.
 *
 * 채팅은 새 서버 기능이 아니라, 마스토돈의 "직접 메시지(DM)" 위에 만든 화면이다.
 *   - 방(대화) 목록  = 마스토돈 대화 목록 API (/api/v1/conversations)
 *   - 방 안의 메시지 = 한 DM 글타래(원글 + 답글들)
 *   - 메시지 보내기  = 공개범위 "direct" 게시물을 이전 메시지에 답글로 올림
 *   - 참가자        = 메시지에 @멘션된 계정들 (봇도 그냥 계정이라 똑같이 추가 가능)
 */
import { apiRequestGet, apiRequestPost, apiRequestPut } from 'mastodon/api';
import type { ApiAccountJSON } from 'mastodon/api_types/accounts';
import type { ApiStatusJSON } from 'mastodon/api_types/statuses';
import { compareId } from 'mastodon/compare_id';

/** 마스토돈 대화(=채팅방) 한 개 */
export interface ApiConversationJSON {
  id: string;
  unread: boolean;
  name?: string | null; // [채팅] 관리자가 정한 방 이름 (없으면 참가자 이름으로 표시)
  accounts: ApiAccountJSON[]; // 나를 뺀 참가자들
  last_status: ApiStatusJSON | null;
}

/** 방 목록 불러오기 (최근 대화 순) */
export const fetchConversations = () =>
  apiRequestGet<ApiConversationJSON[]>('v1/conversations', { limit: 40 });

/** 방을 "읽음"으로 표시 */
export const markConversationRead = (id: string) =>
  apiRequestPost(`v1/conversations/${id}/read`);

/**
 * 방 안의 메시지 전체 불러오기.
 * 마지막 메시지의 "앞뒤 글(context)"을 받아서, DM 만 골라 오래된 순으로 정렬한다.
 */
export const fetchMessages = async (lastStatusId: string) => {
  const [status, context] = await Promise.all([
    apiRequestGet<ApiStatusJSON>(`v1/statuses/${lastStatusId}`),
    apiRequestGet<{ ancestors: ApiStatusJSON[]; descendants: ApiStatusJSON[] }>(
      `v1/statuses/${lastStatusId}/context`,
    ),
  ]);

  return [...context.ancestors, status, ...context.descendants]
    .filter((s) => s.visibility === 'direct') // DM 이 아닌 글은 채팅에 안 보이게
    .sort((a, b) => compareId(a.id, b.id)); // 오래된 → 최신 (채팅은 아래가 최신)
};

/**
 * 메시지 보내기.
 * 참가자 전원을 @멘션해야 마스토돈이 그 사람들에게 DM 을 전달한다.
 * (화면에서는 이 @멘션 글자를 숨겨서 보여 준다 → utils.ts 의 toChatText)
 */
export const sendMessage = ({
  text,
  participants,
  inReplyToId,
}: {
  text: string;
  participants: Pick<ApiAccountJSON, 'acct'>[];
  inReplyToId?: string;
}) => {
  const mentions = participants.map((a) => `@${a.acct}`).join(' ');

  return apiRequestPost<ApiStatusJSON>('v1/statuses', {
    status: `${mentions} ${text}`,
    visibility: 'direct',
    in_reply_to_id: inReplyToId,
  });
};

/** 아이디(@admin 등)로 계정 하나 찾기 — 관리자 자동 참가에 사용 */
export const lookupAccount = (acct: string) =>
  apiRequestGet<ApiAccountJSON>('v1/accounts/lookup', { acct });

/** [채팅] 방 이름 바꾸기 (관리자만 가능 — 서버가 다시 한 번 확인함). 빈 값이면 이름 지움 */
export const renameConversation = (id: string, name: string) =>
  apiRequestPut<ApiConversationJSON>(`v1/conversations/${id}`, { name });

/** [채팅] 이 서버에 가입된 유저 전체 (참가자 고르기 목록용, 이름순) */
export const fetchLocalAccounts = () =>
  apiRequestGet<ApiAccountJSON[]>('v1/local_accounts');
