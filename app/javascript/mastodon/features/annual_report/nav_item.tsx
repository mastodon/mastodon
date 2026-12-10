import { useCallback } from 'react';
import type { FC } from 'react';

import { FormattedMessage } from 'react-intl';

import { PlanetIcon } from '@phosphor-icons/react';

import { openModal } from '@/mastodon/actions/modal';
import { Badge } from '@/mastodon/components/badge';
import { MenuItem } from '@/mastodon/components/menu';
import {
  createAppSelector,
  useAppDispatch,
  useAppSelector,
} from '@/mastodon/store';

const selectReportModalOpen = createAppSelector(
  [(state) => state.modal.getIn(['stack', 0, 'modalType'])],
  (modalType) => modalType === 'ANNUAL_REPORT',
);

export const AnnualReportMenuItem: FC = () => {
  const { state, year } = useAppSelector((state) => state.annualReport);
  const active = useAppSelector(selectReportModalOpen);

  const dispatch = useAppDispatch();
  const handleClick = useCallback(() => {
    dispatch(openModal({ modalType: 'ANNUAL_REPORT', modalProps: {} }));
  }, [dispatch]);

  if (!year || !state || state === 'ineligible') {
    return null;
  }

  return (
    <MenuItem
      active={active}
      onClick={handleClick}
      icon={PlanetIcon}
      trailingContent={
        <Badge
          label={
            <FormattedMessage
              id='annual_report.nav_item.badge'
              defaultMessage='New'
            />
          }
        />
      }
    >
      Wrapstodon {year}
    </MenuItem>
  );
};
