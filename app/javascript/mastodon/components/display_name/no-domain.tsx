import type { ComponentPropsWithoutRef, FC } from 'react';

import classNames from 'classnames';

import { AnimateEmojiProvider } from '../emoji/context';
import { EmojiHTML } from '../emoji/html';
import { Skeleton } from '../skeleton';

import type { DisplayNameProps } from './index';

export const DisplayNameWithoutDomain: FC<
  Omit<DisplayNameProps, 'variant'> & ComponentPropsWithoutRef<'span'>
> = ({ account, className, children, localDomain: _, ...props }) => {
  return (
    <AnimateEmojiProvider
      {...props}
      as='span'
      className={classNames('display-name', className)}
    >
      <strong className='display-name__html'>
        {account ? (
          <EmojiHTML
            htmlString={account.display_name_html}
            as='bdi'
            extraEmojis={account.emojis}
          />
        ) : (
          <Skeleton width='10ch' />
        )}
      </strong>
      {children}
    </AnimateEmojiProvider>
  );
};
