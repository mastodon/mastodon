import { useCallback, useMemo, useState } from 'react';

import { FormattedMessage } from 'react-intl';

import { Button } from '@/mastodon/components/button';
import { CopyPasteText } from '@/mastodon/components/copy_paste_text';
import {
  CheckboxField,
  TextInputField,
} from '@/mastodon/components/form_fields';
import {
  ModalActions,
  ModalBody,
  ModalShell,
  ModalTitle,
} from '@/mastodon/components/modal_shell/redesign';
import { useToggle } from '@/mastodon/hooks/useToggle';
import { domain } from '@/mastodon/initial_state';

import classes from './styles.module.scss';

const AccountEmbedModal: React.FC<{ acct: string; onClose: () => void }> = ({
  acct,
  onClose,
}) => {
  const [showAccount, { onToggle: toggleShowAccount }] = useToggle(true);
  const [numPosts, setNumPosts] = useState(5);
  const handleNumPostsChange: React.ChangeEventHandler<HTMLInputElement> =
    useCallback((event) => {
      const value = event.target.valueAsNumber;
      if (value > 0 && value <= 20) {
        setNumPosts(event.target.valueAsNumber);
      }
    }, []);

  const url = useMemo(
    () => embedUrl({ acct, showAccount, numPosts }),
    [acct, showAccount, numPosts],
  );

  return (
    <ModalShell maxWidth={600}>
      <ModalTitle>
        <FormattedMessage
          id='account.embed_modal.title'
          defaultMessage='Embed your account'
        />
      </ModalTitle>
      <ModalBody>
        <FormattedMessage
          id='account.embed_modal.instructions'
          defaultMessage='Embed your latest posts on your website by copying the code below.'
        />

        <CheckboxField
          label={
            <FormattedMessage
              id='account.embed_modal.name_label'
              defaultMessage='Display account name'
            />
          }
          checked={showAccount}
          onChange={toggleShowAccount}
        />
        <TextInputField
          label={
            <FormattedMessage
              id='account.embed_modal.num_posts_label'
              defaultMessage='Number of posts'
            />
          }
          type='number'
          min={1}
          max={20}
          value={numPosts}
          onChange={handleNumPostsChange}
        />

        <CopyPasteText
          value={`<iframe src="${url}" width="500" height="800"></iframe>`}
        />

        <FormattedMessage
          id='embed.preview'
          defaultMessage='Here is what it will look like:'
        />

        <iframe
          src={url}
          sandbox='allow-scripts allow-same-origin'
          title='Preview'
          className={classes.embedIframe}
          // eslint-disable-next-line react/no-unknown-property
          credentialless
        />
      </ModalBody>

      <ModalActions align='right'>
        <Button color='accent' variant='solid' onClick={onClose}>
          <FormattedMessage id='report.close' defaultMessage='Done' />
        </Button>
      </ModalActions>
    </ModalShell>
  );
};

function embedUrl({
  acct,
  showAccount,
  numPosts,
}: {
  acct: string;
  showAccount: boolean;
  numPosts: number;
}) {
  const isSecure = window.location.protocol === 'https:';
  return `http${isSecure ? 's' : ''}://${domain}/@${acct}/embed?show_account=${showAccount ? 'true' : 'false'}&num_posts=${numPosts}`;
}

export default AccountEmbedModal;
