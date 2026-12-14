import { DisplayName } from '@/mastodon/components/display_name';
import type { AccountShapeFull } from '@/mastodon/models/account';

export const TimelineAccount: React.FC<{ account: AccountShapeFull }> = ({
  account,
}) => {
  return (
    <div>
      <DisplayName account={account} />
    </div>
  );
};
