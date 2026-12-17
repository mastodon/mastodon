/**
 * [채팅] 오른쪽 대화창 (트위터 DM 대화창과 같은 모양)
 *
 *   ┌ 머리줄: ← 뒤로 | 사진 · 이름들 | [참가자 추가]
 *   ├ 메시지: 내 것은 오른쪽 파란 말풍선, 상대는 왼쪽 회색 말풍선
 *   └ 입력창: 아래 고정. Enter = 보내기, Shift+Enter = 줄바꿈
 *
 * isNew 일 때는 "새 채팅 만들기" 화면: 참가자를 고르고 첫 메시지를 보내면 방이 생긴다.
 */
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';

import { FormattedMessage, defineMessages, useIntl } from 'react-intl';

import classNames from 'classnames';
import { useHistory } from 'react-router-dom';

import ArrowBackIcon from '@/material-icons/400-24px/arrow_back.svg?react';
import EditIcon from '@/material-icons/400-24px/edit.svg?react';
import PersonAddIcon from '@/material-icons/400-24px/person_add.svg?react';
import SendIcon from '@/material-icons/400-24px/send.svg?react';
import type { ApiAccountJSON } from 'mastodon/api_types/accounts';
import type { ApiStatusJSON } from 'mastodon/api_types/statuses';
import { Avatar } from 'mastodon/components/avatar';
import { Icon } from 'mastodon/components/icon';
import { useIdentity } from 'mastodon/identity_context';
import { me } from 'mastodon/initial_state';

import type { ApiConversationJSON } from '../api';
import {
  fetchConversations,
  fetchMessages,
  lookupAccount,
  markConversationRead,
  sendMessage,
} from '../api';
import { CHAT_ADMIN_ACCT } from '../config';
import {
  conversationTitle,
  formatShortTime,
  isAdministrator,
  toChatText,
} from '../utils';

import { AccountPicker } from './account_picker';
import { RenameForm } from './rename_form';

/** 새 메시지를 확인하는 주기 (5초) */
const POLL_INTERVAL = 5000;

const messages = defineMessages({
  back: { id: 'messages.back', defaultMessage: 'Back' },
  addPeople: { id: 'messages.add_people', defaultMessage: 'Add people' },
  placeholder: {
    id: 'messages.compose.placeholder',
    defaultMessage: 'Start a new message',
  },
  send: { id: 'messages.compose.send', defaultMessage: 'Send' },
  rename: { id: 'messages.rename', defaultMessage: 'Change group name' },
  newTitle: { id: 'messages.new.title', defaultMessage: 'New message' },
});

export const ChatView: React.FC<{
  conversation?: ApiConversationJSON;
  isNew?: boolean;
  onChanged: () => void; // 보낸 뒤 방 목록을 새로고침하도록 부모에게 알림
}> = ({ conversation, isNew = false, onChanged }) => {
  const intl = useIntl();
  const history = useHistory();

  const [chat, setChat] = useState<ApiStatusJSON[]>([]);
  const [text, setText] = useState('');
  const [sending, setSending] = useState(false);
  const [showPicker, setShowPicker] = useState(isNew);
  // 이번에 새로 추가한 참가자 (다음 메시지부터 함께 멘션됨)
  const [added, setAdded] = useState<ApiAccountJSON[]>([]);

  const bottomRef = useRef<HTMLDivElement>(null);

  // [방 이름] 관리자만 이름 바꾸기 버튼이 보인다
  const { permissions } = useIdentity();
  const canRename = isAdministrator(permissions) && !!conversation && !isNew;
  const [renaming, setRenaming] = useState(false);

  // [관리자 자동 참가] 관리자 계정 정보를 한 번 불러온다
  const [admin, setAdmin] = useState<ApiAccountJSON | null>(null);
  useEffect(() => {
    lookupAccount(CHAT_ADMIN_ACCT)
      .then((account) => {
        setAdmin(account);
        return account;
      })
      .catch(() => undefined);
  }, []);

  // 방 참가자 = 관리자 + 대화 목록이 알려 준 사람들 + 이번에 추가한 사람들
  // (나 자신은 빼고, 같은 사람은 한 번만)
  // (useMemo: 값이 바뀔 때만 다시 계산)
  const participants = useMemo(() => {
    const list: ApiAccountJSON[] = [];
    [admin, ...(conversation?.accounts ?? []), ...added].forEach((a) => {
      if (a && a.id !== me && !list.some((b) => b.id === a.id)) {
        list.push(a);
      }
    });
    return list;
  }, [admin, conversation?.accounts, added]);

  // 관리자 말고 다른 사람이 있는지 (새 채팅에서 상대를 골랐는지 확인용)
  const others = participants.filter((a) => a.id !== admin?.id);

  const isGroup = participants.length > 1;
  const lastId = chat.at(-1)?.id ?? conversation?.last_status?.id;

  // ── 메시지 불러오기 + 5초마다 새 메시지 확인 ─────────────────
  useEffect(() => {
    if (!lastId) return;

    let cancelled = false;

    const load = () => {
      // 화면이 안 보일 때(다른 탭)는 확인하지 않음
      if (document.visibilityState === 'hidden') return;

      fetchMessages(lastId)
        .then((list) => {
          if (!cancelled) setChat(list);
          return list;
        })
        .catch(() => undefined);
    };

    load();
    const timer = setInterval(load, POLL_INTERVAL);

    return () => {
      cancelled = true;
      clearInterval(timer);
    };
  }, [lastId]);

  // 방에 들어오면 "읽음" 처리
  useEffect(() => {
    if (conversation?.unread) {
      markConversationRead(conversation.id)
        .then(onChanged)
        .catch(() => undefined);
    }
  }, [conversation?.id, conversation?.unread, onChanged]);

  // 새 메시지가 오면 맨 아래로 스크롤
  useEffect(() => {
    bottomRef.current?.scrollIntoView({ block: 'end' });
  }, [chat.length]);

  // (방이 바뀌면 상위 화면에서 key 를 바꿔 이 컴포넌트를 새로 만들기 때문에
  //  여기서 따로 상태를 초기화할 필요가 없다)

  // ── 보내기 ─────────────────────────────────────────────────
  const handleSend = useCallback(() => {
    const body = text.trim();
    // 관리자 정보를 아직 못 불러왔으면 보내지 않는다 (관리자가 빠진 DM 방지)
    if (!body || sending || participants.length === 0 || !admin) return;

    setSending(true);

    sendMessage({ text: body, participants, inReplyToId: lastId })
      .then(async (status) => {
        setText('');
        setChat((prev) => [...prev, status]);
        onChanged();

        // 새 채팅이었다면, 방금 생긴 방을 찾아서 그 방 주소로 이동
        if (isNew) {
          const list = await fetchConversations();
          const created = list.find((c) => c.last_status?.id === status.id);
          if (created) history.replace(`/messages/${created.id}`);
        }

        return status;
      })
      .catch(() => undefined)
      .finally(() => {
        setSending(false);
      });
  }, [text, sending, participants, admin, lastId, onChanged, isNew, history]);

  // Enter = 보내기 / Shift+Enter = 줄바꿈
  // 한글 입력 중(조합 중)에는 Enter 가 글자 확정용이므로 보내지 않는다
  const handleKeyDown = useCallback(
    (e: React.KeyboardEvent<HTMLTextAreaElement>) => {
      if (e.key === 'Enter' && !e.shiftKey && !e.nativeEvent.isComposing) {
        e.preventDefault();
        handleSend();
      }
    },
    [handleSend],
  );

  const handleTextChange = useCallback(
    (e: React.ChangeEvent<HTMLTextAreaElement>) => {
      setText(e.target.value);
    },
    [],
  );

  const handleBack = useCallback(() => {
    history.push('/messages');
  }, [history]);

  const togglePicker = useCallback(() => {
    setShowPicker((v) => !v);
  }, []);

  const toggleRename = useCallback(() => {
    setRenaming((v) => !v);
  }, []);

  const handleRenamed = useCallback(() => {
    setRenaming(false);
    onChanged(); // 방 목록을 새로 받아 오면 제목도 새 이름으로 바뀜
  }, [onChanged]);

  // [방 이름] 이름이 있으면 이름, 없으면 참가자 이름들
  const title =
    isNew && others.length === 0
      ? intl.formatMessage(messages.newTitle)
      : conversationTitle(conversation?.name, participants);

  // 제목 아래 작은 글씨: 1:1 이면 @아이디, 이름 붙은 방이면 참가자 이름들
  const subtitle = conversation?.name
    ? participants.map((a) => a.display_name || a.username).join(', ')
    : participants.length === 1
      ? `@${participants[0]?.acct}`
      : null;

  return (
    <section className='messages-chat'>
      {/* ── 머리줄 ── */}
      <header className='messages-chat__header'>
        <button
          type='button'
          className='messages-icon-button messages-chat__back'
          onClick={handleBack}
          aria-label={intl.formatMessage(messages.back)}
        >
          <Icon id='arrow-left' icon={ArrowBackIcon} />
        </button>

        {participants[0] && <Avatar account={participants[0]} size={32} />}

        <span className='messages-chat__title'>
          <strong>{title}</strong>
          {subtitle && <span>{subtitle}</span>}
        </span>

        {/* [방 이름] 관리자에게만 보이는 이름 바꾸기 버튼 */}
        {canRename && (
          <button
            type='button'
            className={classNames('messages-icon-button', {
              active: renaming,
            })}
            onClick={toggleRename}
            aria-label={intl.formatMessage(messages.rename)}
            title={intl.formatMessage(messages.rename)}
          >
            <Icon id='pencil' icon={EditIcon} />
          </button>
        )}

        <button
          type='button'
          className={classNames('messages-icon-button', {
            active: showPicker,
          })}
          onClick={togglePicker}
          aria-label={intl.formatMessage(messages.addPeople)}
          title={intl.formatMessage(messages.addPeople)}
        >
          <Icon id='person-add' icon={PersonAddIcon} />
        </button>
      </header>

      {/* ── [방 이름] 이름 바꾸기 입력칸 ── */}
      {renaming && conversation && (
        <div className='messages-chat__picker'>
          <RenameForm
            conversationId={conversation.id}
            currentName={conversation.name ?? ''}
            onDone={handleRenamed}
          />
        </div>
      )}

      {/* ── 참가자 추가 (봇도 계정이므로 여기서 똑같이 추가) ── */}
      {showPicker && (
        <div className='messages-chat__picker'>
          <AccountPicker
            selected={added}
            onChange={setAdded}
            excludeIds={participants.map((a) => a.id)}
          />
          {!isNew && added.length > 0 && (
            <p className='messages-chat__hint'>
              <FormattedMessage
                id='messages.add_people.hint'
                defaultMessage='They will join from your next message.'
              />
            </p>
          )}
        </div>
      )}

      {/* ── 메시지 목록 ── */}
      <div className='messages-chat__scroll'>
        {chat.map((status, i) => {
          const mine = status.account.id === me;
          const prev = chat[i - 1];
          const next = chat[i + 1];
          // 같은 사람이 연달아 보낸 메시지는 사진·이름을 한 번만 표시
          const firstOfRun = prev?.account.id !== status.account.id;
          const lastOfRun = next?.account.id !== status.account.id;

          return (
            <div
              key={status.id}
              className={classNames('messages-bubble-row', {
                'messages-bubble-row--mine': mine,
                'messages-bubble-row--run-end': lastOfRun,
              })}
            >
              {!mine && (
                <span className='messages-bubble-row__avatar'>
                  {lastOfRun && <Avatar account={status.account} size={32} />}
                </span>
              )}

              <div className='messages-bubble-row__body'>
                {!mine && isGroup && firstOfRun && (
                  <span className='messages-bubble-row__name'>
                    {status.account.display_name || status.account.username}
                    {status.account.bot && (
                      <span className='messages-bot-badge'>
                        <FormattedMessage
                          id='messages.bot_badge'
                          defaultMessage='Bot'
                        />
                      </span>
                    )}
                  </span>
                )}

                <div className='messages-bubble'>
                  {toChatText(status.content)}
                </div>

                {lastOfRun && (
                  <span className='messages-bubble-row__time'>
                    {formatShortTime(status.created_at, intl.locale)}
                  </span>
                )}
              </div>
            </div>
          );
        })}
        <div ref={bottomRef} />
      </div>

      {/* ── 입력창 ── */}
      <div className='messages-composer'>
        <textarea
          className='messages-composer__input'
          value={text}
          onChange={handleTextChange}
          onKeyDown={handleKeyDown}
          placeholder={intl.formatMessage(messages.placeholder)}
          rows={1}
          disabled={participants.length === 0}
        />
        <button
          type='button'
          className='messages-icon-button messages-composer__send'
          onClick={handleSend}
          disabled={
            !text.trim() || sending || participants.length === 0 || !admin
          }
          aria-label={intl.formatMessage(messages.send)}
        >
          <Icon id='send' icon={SendIcon} />
        </button>
      </div>
    </section>
  );
};
