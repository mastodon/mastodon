/**
 * [답글 이어 보기] 홈 타임라인용 "가짜 줄" 두 가지.
 *
 *  1) ThreadGapLink : 원글과 최신 답글 사이에 끼는 "더 많은 답글 보기" 링크.
 *                     누르면 원글 상세 페이지로 가서 전체 답글을 본다.
 *  2) ThreadEnd     : 덩어리 맨 아래의 구분선. 글자는 없다.
 */
import { FormattedMessage } from 'react-intl';

import { Link } from 'react-router-dom';

import { useAppSelector } from 'mastodon/store';

export const ThreadGapLink: React.FC<{ rootId: string }> = ({ rootId }) => {
  // 원글 작성자의 @아이디로 상세 페이지 주소를 만든다
  const acct = useAppSelector((state) => {
    const accountId = state.statuses.getIn([rootId, 'account']) as
      | string
      | undefined;
    return accountId ? state.accounts.get(accountId)?.acct : undefined;
  });

  if (!acct) {
    return null; // 아직 데이터가 없으면 아무것도 안 그림
  }

  return (
    <div className='status-thread-gap'>
      <Link to={`/@${acct}/${rootId}`} className='status-thread-gap__link'>
        <FormattedMessage
          id='home.thread.show_more_replies'
          defaultMessage='Show more replies'
        />
      </Link>
    </div>
  );
};

export const ThreadEnd: React.FC = () => <div className='status-thread-end' />;
