/**
 * [채팅] 채팅방 이름 바꾸기 입력칸 (관리자에게만 보임)
 *
 * 저장하면 서버에 이름을 보내고, 모든 참가자의 방 목록·제목에 같은 이름이 보인다.
 * 비워서 저장하면 이름이 지워지고 다시 참가자 이름으로 표시된다.
 */
import { useCallback, useState } from 'react';

import { FormattedMessage, defineMessages, useIntl } from 'react-intl';

import { renameConversation } from '../api';

const messages = defineMessages({
  placeholder: {
    id: 'messages.rename.placeholder',
    defaultMessage: 'Group name',
  },
});

/** 서버와 같은 최대 글자 수 (conversations_controller.rb 의 MAX_NAME_LENGTH) */
const MAX_LENGTH = 50;

export const RenameForm: React.FC<{
  conversationId: string;
  currentName: string;
  onDone: () => void;
}> = ({ conversationId, currentName, onDone }) => {
  const intl = useIntl();
  const [value, setValue] = useState(currentName);
  const [saving, setSaving] = useState(false);
  const [failed, setFailed] = useState(false);

  const handleChange = useCallback((e: React.ChangeEvent<HTMLInputElement>) => {
    setValue(e.target.value);
  }, []);

  const handleSubmit = useCallback(
    (e: React.SyntheticEvent<HTMLFormElement>) => {
      e.preventDefault();
      setSaving(true);
      setFailed(false);

      renameConversation(conversationId, value.trim())
        .then((result) => {
          onDone();
          return result;
        })
        .catch(() => {
          setFailed(true); // 관리자가 아니거나 네트워크 오류
        })
        .finally(() => {
          setSaving(false);
        });
    },
    [conversationId, value, onDone],
  );

  return (
    <form className='messages-rename' onSubmit={handleSubmit}>
      <input
        type='text'
        className='messages-picker__input'
        value={value}
        onChange={handleChange}
        maxLength={MAX_LENGTH}
        placeholder={intl.formatMessage(messages.placeholder)}
        // eslint-disable-next-line jsx-a11y/no-autofocus
        autoFocus
      />
      <button type='submit' className='button' disabled={saving}>
        <FormattedMessage id='messages.rename.save' defaultMessage='Save' />
      </button>

      {failed && (
        <p className='messages-chat__hint'>
          <FormattedMessage
            id='messages.rename.failed'
            defaultMessage='Could not change the name.'
          />
        </p>
      )}
    </form>
  );
};
