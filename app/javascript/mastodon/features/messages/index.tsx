/**
 * [채팅] 트위터 DM 같은 채팅 페이지 (/messages)
 *
 * 주소별 화면
 *   /messages        → 방 목록
 *   /messages/new    → 새 채팅 만들기 (참가자 고르기 + 첫 메시지)
 *   /messages/:id    → 해당 방 대화창
 *
 * 화면 배치 (트위터와 동일)
 *   - 넓은 화면 : 왼쪽 방 목록 + 오른쪽 대화창 (두 칸)
 *   - 좁은 화면 : 목록 ↔ 대화창 중 하나만 전체 화면, 뒤로가기로 전환
 *   (칸 나누기는 CSS 가 화면 너비를 보고 결정 → styles/mastodon/messages.scss)
 */
import { useCallback, useEffect, useState } from 'react';

import { FormattedMessage, defineMessages, useIntl } from 'react-intl';

import classNames from 'classnames';
import { Link } from 'react-router-dom';

import { Helmet } from '@unhead/react/helmet';

import EditSquareIcon from '@/material-icons/400-24px/edit_square.svg?react';
import { Column } from 'mastodon/components/column';
import { Icon } from 'mastodon/components/icon';

import type { ApiConversationJSON } from './api';
import { fetchConversations } from './api';
import { notifyChatChanged } from './chat_watcher';
import { ChatView } from './components/chat_view';
import { ConversationList } from './components/conversation_list';

/** 방 목록을 새로고침하는 주기 (15초) */
const LIST_POLL_INTERVAL = 15000;

const titleMessages = defineMessages({
  title: { id: 'messages.title', defaultMessage: 'Messages' },
  newMessage: { id: 'messages.new.title', defaultMessage: 'New message' },
});

const Messages: React.FC<{
  params?: { id?: string };
  multiColumn?: boolean;
}> = ({ params, multiColumn }) => {
  const intl = useIntl();
  const routeId = params?.id;
  const isNew = routeId === 'new';
  const activeId = isNew ? undefined : routeId;

  const [conversations, setConversations] = useState<ApiConversationJSON[]>([]);
  const [loading, setLoading] = useState(true);

  // 방 목록 불러오기
  const refresh = useCallback(() => {
    fetchConversations()
      .then((list) => {
        setConversations(list);
        return list;
      })
      .catch(() => undefined)
      .finally(() => {
        setLoading(false);
      });
  }, []);

  // 읽음 처리·보내기·방 이름 변경 뒤: 목록 + 메뉴 숫자 배지 바로 갱신
  const handleChanged = useCallback(() => {
    refresh();
    notifyChatChanged();
  }, [refresh]);

  // 처음 열 때 + 15초마다 목록 새로고침
  useEffect(() => {
    refresh();
    const timer = setInterval(() => {
      if (document.visibilityState !== 'hidden') refresh();
    }, LIST_POLL_INTERVAL);
    return () => {
      clearInterval(timer);
    };
  }, [refresh]);

  const active = conversations.find((c) => c.id === activeId);
  const showChat = isNew || !!activeId; // 좁은 화면에서 대화창을 보여 줄지

  return (
    <Column
      bindToDocument={!multiColumn}
      label={intl.formatMessage(titleMessages.title)}
      className='messages-page'
    >
      <div
        className={classNames('messages-layout', {
          'messages-layout--chat-open': showChat,
        })}
      >
        {/* ── 왼쪽: 방 목록 ── */}
        <aside className='messages-layout__list'>
          <header className='messages-list-header'>
            <h1>
              <FormattedMessage id='messages.title' defaultMessage='Messages' />
            </h1>
            <Link
              to='/messages/new'
              className='messages-icon-button'
              title={intl.formatMessage(titleMessages.newMessage)}
              aria-label={intl.formatMessage(titleMessages.newMessage)}
            >
              <Icon id='edit' icon={EditSquareIcon} />
            </Link>
          </header>

          <ConversationList
            conversations={conversations}
            activeId={activeId}
            loading={loading}
          />
        </aside>

        {/* ── 오른쪽: 대화창 ── */}
        <div className='messages-layout__chat'>
          {showChat ? (
            // 목록이 아직 안 왔으면(주소로 바로 들어온 경우) 잠깐 기다림
            isNew || active ? (
              <ChatView
                key={isNew ? 'new' : active?.id}
                conversation={active}
                isNew={isNew}
                onChanged={handleChanged}
              />
            ) : null
          ) : (
            <div className='messages-placeholder'>
              <strong>
                <FormattedMessage
                  id='messages.placeholder.title'
                  defaultMessage='Select a message'
                />
              </strong>
              <FormattedMessage
                id='messages.placeholder.body'
                defaultMessage='Choose from your existing conversations, or start a new one.'
              />
              <Link to='/messages/new' className='button'>
                <FormattedMessage
                  id='messages.new.title'
                  defaultMessage='New message'
                />
              </Link>
            </div>
          )}
        </div>
      </div>

      <Helmet>
        <title>{intl.formatMessage(titleMessages.title)}</title>
        <meta name='robots' content='noindex' />
      </Helmet>
    </Column>
  );
};

// eslint-disable-next-line import/no-default-export
export default Messages;
