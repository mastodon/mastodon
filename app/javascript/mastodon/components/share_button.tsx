import { useCallback, useMemo, useState } from 'react';

import { defineMessages, FormattedMessage } from 'react-intl';

import { ShareNetworkIcon } from '@phosphor-icons/react';
import type { DistributedOmit } from 'type-fest';

import { showAlert } from '../actions/alerts';
import { useAppDispatch } from '../store/typed_functions';

import { Button, IconButton } from './button';
import type { ButtonProps, IconButtonProps } from './button';
import { CopyButton, CopyIconButton } from './copy_button';
import type { IconProp } from './icon';

const supportsNativeShare = 'share' in navigator;

export const ShareButton: React.FC<
  DistributedOmit<ButtonProps, 'onClick' | 'children'> & {
    value: string;
    children?: React.ReactNode | ((wasShared: boolean) => React.ReactNode);
    noCopy?: boolean;
  }
> = ({ value, children, noCopy, ...props }) => {
  const { onShare, hasShared } = useNativeShare(value);

  if (!supportsNativeShare) {
    if (noCopy) {
      return null;
    }
    return (
      <CopyButton value={value} {...props}>
        {children ?? (
          <FormattedMessage id='share_button.copy' defaultMessage='Copy URL' />
        )}
      </CopyButton>
    );
  }

  const label =
    typeof children === 'function'
      ? children(hasShared)
      : (children ?? (
          <FormattedMessage id='share_button.share' defaultMessage='Share' />
        ));

  return (
    <Button onClick={onShare} {...props}>
      {label}
    </Button>
  );
};

export const ShareIconButton: React.FC<
  DistributedOmit<IconButtonProps, 'onClick' | 'icon' | 'children'> & {
    value: string;
    icon?: IconProp;
    children?: React.ReactNode;
    noCopy?: boolean;
  }
> = ({ value, children, icon, noCopy, ...props }) => {
  const { onShare, hasShared } = useNativeShare(value);

  if (!supportsNativeShare) {
    if (noCopy) {
      return null;
    }

    return (
      <CopyIconButton value={value} icon={icon} {...props}>
        {children ?? (
          <FormattedMessage id='share_button.copy' defaultMessage='Copy URL' />
        )}
      </CopyIconButton>
    );
  }

  return (
    <IconButton
      {...props}
      onClick={onShare}
      icon={icon ?? ShareNetworkIcon}
      variant={hasShared ? 'solid' : props.variant}
    >
      {children ?? (
        <FormattedMessage id='share_button.share' defaultMessage='Share' />
      )}
    </IconButton>
  );
};

const messages = defineMessages({
  shared: {
    id: 'share_button.shared',
    defaultMessage: 'Shared',
  },
  errorNotAllowed: {
    id: 'share_button.error_not_allowed',
    defaultMessage: 'Sharing is not allowed by the browser',
  },
  error: {
    id: 'share_button.error_generic',
    defaultMessage: 'Sharing failed',
  },
});

export const SHARE_RESET_MS = 700;

export function useNativeShare(data: string | ShareData) {
  const [hasShared, setHasShared] = useState(false);
  const dispatch = useAppDispatch();

  // Try the string as a URL, otherwise just return as a text share.
  const shareData: ShareData = useMemo(() => {
    if (typeof data !== 'string') {
      return data;
    }

    try {
      const url = new URL(data).toString();
      return { url };
    } catch {
      return { text: data };
    }
  }, [data]);

  const onShare = useCallback(() => {
    setHasShared(true);
    navigator
      .share(shareData)
      .then(() => {
        dispatch(showAlert({ message: messages.shared }));
      })
      .catch((error: unknown) => {
        // Browser forbade the share, so nudge the user to fix that.
        if (error instanceof DOMException && error.name === 'NotAllowedError') {
          dispatch(showAlert({ message: messages.errorNotAllowed }));
        } else if (
          error instanceof DOMException &&
          error.name === 'AbortError'
        ) {
          // The user aborted, so just go back to default immediately.
          setHasShared(false);
        } else {
          // Otherwise show a generic error message.
          dispatch(showAlert({ message: messages.error }));
        }
      });

    // Set the state back to unshared after a bit.
    setTimeout(() => {
      setHasShared(false);
    }, SHARE_RESET_MS);
  }, [shareData, dispatch]);

  return { onShare, hasShared };
}
