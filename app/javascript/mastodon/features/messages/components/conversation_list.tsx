/**
 * [채팅] 왼쪽 방 목록 (트위터 DM 목록과 같은 모양)
 *
 *   [사진]  이름, 이름2  @아이디 · 시간
 *           마지막 메시지 미리보기…              ● (안 읽음)
 */
import { FormattedMessage, useIntl } from 'react-intl';

import classNames from 'classnames';
import { Link } from 'react-router-dom';

import { Avatar } from 'mastodon/components/avatar';

import type { ApiConversationJSON } from '../api';
import { conversationTitle, formatShortTime, toChatText } from '../utils';

export const ConversationList: React.FC<{
  conversations: ApiConversationJSON[];
  activeId?: string;
  loading: boolean;
}> = ({ conversations, activeId, loading }) => {
  const intl = useIntl();

  if (!loading && conversations.length === 0) {
    return (
      <div className='messages-empty'>
        <strong>
          <FormattedMessage
            id='messages.empty.title'
            defaultMessage='Welcome to your inbox!'
          />
        </strong>
        <FormattedMessage
          id='messages.empty.body'
          defaultMessage='Start a conversation with the button above.'
        />
      </div>
    );
  }

  return (
    <ul className='messages-list'>
      {conversations.map((c) => {
        const first = c.accounts[0];
        // [채팅] 방 이름이 있으면 이름, 없으면 참가자 이름들
        const names = conversationTitle(c.name, c.accounts);

        return (
          <li key={c.id}>
            <Link
              to={`/messages/${c.id}`}
              className={classNames('messages-list__item', {
                'messages-list__item--active': c.id === activeId,
                'messages-list__item--unread': c.unread,
              })}
            >
              {first && <Avatar account={first} size={40} />}

              <span className='messages-list__body'>
                <span className='messages-list__top'>
                  <strong className='messages-list__names'>{names}</strong>
                  {first && !c.name && c.accounts.length === 1 && (
                    <span className='messages-list__acct'>@{first.acct}</span>
                  )}
                  {c.last_status && (
                    <span className='messages-list__time'>
                      · {formatShortTime(c.last_status.created_at, intl.locale)}
                    </span>
                  )}
                </span>

                <span className='messages-list__preview'>
                  {toChatText(c.last_status?.content)}
                </span>
              </span>

              {c.unread && <span className='messages-list__dot' aria-hidden />}
            </Link>
          </li>
        );
      })}
    </ul>
  );
};
