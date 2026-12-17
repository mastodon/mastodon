/**
 * [채팅] 참가자 고르기 (새 채팅 만들기 / 방에 참가자 추가 에서 같이 씀)
 *
 * 처음에는 이 서버의 유저 전체를 이름순으로 보여 주고,
 * 입력하면 이름·아이디로 바로 걸러서 보여 준다(서버에 다시 묻지 않음).
 * 누르면 선택 목록(칩)에 추가된다. 봇 계정도 똑같이 고를 수 있다.
 */
import { useCallback, useEffect, useState } from 'react';

import { FormattedMessage, useIntl, defineMessages } from 'react-intl';

import type { ApiAccountJSON } from 'mastodon/api_types/accounts';
import { Avatar } from 'mastodon/components/avatar';
import { me } from 'mastodon/initial_state';

import { fetchLocalAccounts } from '../api';

const messages = defineMessages({
  placeholder: {
    id: 'messages.picker.placeholder',
    defaultMessage: 'Search people',
  },
  remove: { id: 'messages.picker.remove', defaultMessage: 'Remove' },
});

export const AccountPicker: React.FC<{
  selected: ApiAccountJSON[];
  onChange: (accounts: ApiAccountJSON[]) => void;
  /** 이미 방에 있어서 고를 필요 없는 계정 ID */
  excludeIds?: string[];
}> = ({ selected, onChange, excludeIds = [] }) => {
  const intl = useIntl();
  const [query, setQuery] = useState('');
  const [allAccounts, setAllAccounts] = useState<ApiAccountJSON[]>([]);

  // 처음 열 때 서버 유저 전체를 한 번 불러온다
  useEffect(() => {
    let cancelled = false;

    fetchLocalAccounts()
      .then((accounts) => {
        if (!cancelled) setAllAccounts(accounts);
        return accounts;
      })
      .catch(() => undefined);

    return () => {
      cancelled = true;
    };
  }, []);

  const handleChange = useCallback((e: React.ChangeEvent<HTMLInputElement>) => {
    setQuery(e.target.value);
  }, []);

  const handleAdd = useCallback(
    (account: ApiAccountJSON) => {
      if (!selected.some((a) => a.id === account.id)) {
        onChange([...selected, account]);
      }
      setQuery('');
    },
    [selected, onChange],
  );

  const handleRemove = useCallback(
    (id: string) => {
      onChange(selected.filter((a) => a.id !== id));
    },
    [selected, onChange],
  );

  // 나 자신, 이미 고른 사람, 이미 방에 있는 사람은 검색 결과에서 뺀다
  const hidden = new Set([me, ...excludeIds, ...selected.map((a) => a.id)]);

  // 입력한 글자가 이름·아이디에 들어 있는 사람만 (대소문자 무시). 빈 칸이면 전체
  const q = query.trim().toLowerCase();
  const visibleResults = allAccounts.filter(
    (a) =>
      !hidden.has(a.id) &&
      (!q ||
        a.acct.toLowerCase().includes(q) ||
        a.display_name.toLowerCase().includes(q)),
  );

  return (
    <div className='messages-picker'>
      {selected.length > 0 && (
        <div className='messages-picker__chips'>
          {selected.map((account) => (
            <Chip
              key={account.id}
              account={account}
              onRemove={handleRemove}
              title={intl.formatMessage(messages.remove)}
            />
          ))}
        </div>
      )}

      <input
        type='search'
        className='messages-picker__input'
        value={query}
        onChange={handleChange}
        placeholder={intl.formatMessage(messages.placeholder)}
        autoComplete='off'
      />

      <ul className='messages-picker__results'>
        {visibleResults.map((account) => (
          <li key={account.id}>
            <ResultItem account={account} onAdd={handleAdd} />
          </li>
        ))}
      </ul>
    </div>
  );
};

/** 고른 사람 칩 (누르면 빠짐) */
const Chip: React.FC<{
  account: ApiAccountJSON;
  onRemove: (id: string) => void;
  title: string;
}> = ({ account, onRemove, title }) => {
  const handleClick = useCallback(() => {
    onRemove(account.id);
  }, [account.id, onRemove]);

  return (
    <button
      type='button'
      className='messages-picker__chip'
      onClick={handleClick}
      title={title}
    >
      <Avatar account={account} size={20} />
      <span>{account.display_name || account.username}</span>
      <span aria-hidden>×</span>
    </button>
  );
};

/** 검색 결과 한 줄 (누르면 추가) */
const ResultItem: React.FC<{
  account: ApiAccountJSON;
  onAdd: (account: ApiAccountJSON) => void;
}> = ({ account, onAdd }) => {
  const handleClick = useCallback(() => {
    onAdd(account);
  }, [account, onAdd]);

  return (
    <button
      type='button'
      className='messages-picker__result'
      onClick={handleClick}
    >
      <Avatar account={account} size={40} />
      <span className='messages-picker__names'>
        <strong>
          {account.display_name || account.username}
          {account.bot && (
            <span className='messages-bot-badge'>
              <FormattedMessage id='messages.bot_badge' defaultMessage='Bot' />
            </span>
          )}
        </strong>
        <span>@{account.acct}</span>
      </span>
    </button>
  );
};
