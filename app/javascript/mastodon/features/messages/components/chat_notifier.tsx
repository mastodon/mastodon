/**
 * [채팅] 새 메시지 알림 팝업
 *
 * 채팅 메시지는 알림창에 안 가는 대신, 새 메시지가 오면 화면 위쪽에
 *   [사진] 보낸 사람 이름
 *          메시지 미리보기…
 * 팝업을 5초 동안 띄운다. 누르면 그 채팅방으로 이동한다.
 * 이미 그 채팅방을 보고 있으면 띄우지 않는다.
 */
import { useCallback, useEffect, useState } from 'react';

import { FormattedMessage } from 'react-intl';

import { useHistory, useLocation } from 'react-router-dom';

import { Avatar } from 'mastodon/components/avatar';
import { useIdentity } from 'mastodon/identity_context';

import type { ApiConversationJSON } from '../api';
import { useNewChatMessage } from '../chat_watcher';
import { conversationTitle, toChatText } from '../utils';

/** 팝업이 떠 있는 시간 (5초) */
const SHOW_DURATION = 5000;

export const ChatNotifier: React.FC = () => {
  const { signedIn } = useIdentity();
  const location = useLocation();
  const history = useHistory();
  const [current, setCurrent] = useState<ApiConversationJSON | null>(null);

  const handleNewMessage = useCallback(
    (conversation: ApiConversationJSON) => {
      // 지금 보고 있는 채팅방이면 팝업 생략
      if (location.pathname === `/messages/${conversation.id}`) return;
      setCurrent(conversation);
    },
    [location.pathname],
  );

  useNewChatMessage(signedIn, handleNewMessage);

  // 5초 뒤 자동으로 닫기
  useEffect(() => {
    if (!current) return;
    const t = setTimeout(() => {
      setCurrent(null);
    }, SHOW_DURATION);
    return () => {
      clearTimeout(t);
    };
  }, [current]);

  const handleOpen = useCallback(() => {
    if (current) history.push(`/messages/${current.id}`);
    setCurrent(null);
  }, [current, history]);

  if (!current?.last_status) return null;

  const sender = current.last_status.account;
  // 그룹 채팅(참가자 2명 이상)이면 방 이름도 같이 보여 줌
  const roomTitle =
    current.accounts.length > 1
      ? conversationTitle(current.name, current.accounts)
      : null;

  return (
    <button
      type='button'
      className='chat-notifier'
      onClick={handleOpen}
      aria-live='polite'
    >
      <Avatar account={sender} size={40} />
      <span className='chat-notifier__body'>
        <strong>
          {sender.display_name || sender.username}
          {roomTitle && (
            <span className='chat-notifier__room'> · {roomTitle}</span>
          )}
        </strong>
        <span className='chat-notifier__preview'>
          {toChatText(current.last_status.content) || (
            <FormattedMessage
              id='messages.notifier.new'
              defaultMessage='New message'
            />
          )}
        </span>
      </span>
    </button>
  );
};
