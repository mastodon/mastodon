import type { Meta, StoryObj } from '@storybook/react-vite';
import { fn } from 'storybook/test';

import { useToggle } from '@/mastodon/hooks/useToggle';
import ChatIcon from '@/material-icons/400-24px/chat.svg?react';
import DownloadIcon from '@/material-icons/400-24px/download.svg?react';
import HeadphonesIcon from '@/material-icons/400-24px/headphones.svg?react';

import { Button, IconButton, ToggleButton, ToggleIconButton } from '.';

const iconArgType = {
  control: 'select',
  options: ['chat', 'download', 'audio'],
  mapping: {
    chat: ChatIcon,
    download: DownloadIcon,
    audio: HeadphonesIcon,
  },
} as const;

const meta = {
  title: 'Components/Button',
  component: Button,
  args: {
    children: 'Action',
    size: 'md',
    variant: 'tonal',
    color: 'neutral',
    disabled: false,
    loading: false,
    as: 'button',
    onClick: fn(),
  },
  argTypes: {
    children: {
      control: 'text',
    },
    as: {
      control: 'inline-radio',
      options: ['button', 'a', 'link'],
    },
    size: {
      control: 'inline-radio',
      options: ['xs', 'sm', 'md', 'lg'],
    },
    variant: {
      control: 'inline-radio',
      options: ['solid', 'tonal', 'ghost'],
    },
    color: {
      control: 'inline-radio',
      options: ['neutral', 'accent', 'destructive', 'media'],
    },
    leadingIcon: iconArgType,
    trailingIcon: iconArgType,
    clipPadding: {
      control: 'boolean',
    },
    onClick: {
      table: {
        disable: true,
      },
    },
  },
  parameters: {
    redesign: true,
  },
} satisfies Meta<typeof Button>;

export default meta;

type Story = StoryObj<typeof meta>;

export const Default: Story = {};

export const IconLeading: Story = {
  args: {
    leadingIcon: ChatIcon,
  },
};

export const IconTrailing: Story = {
  args: {
    trailingIcon: HeadphonesIcon,
  },
};

export const IconOnly: Story = {
  render({ leadingIcon, ...args }) {
    return <IconButton {...args} icon={leadingIcon ?? ChatIcon} />;
  },
  args: {
    leadingIcon: ChatIcon,
  },
};

export const Link: Story = {
  args: {
    as: 'link',
    to: '/example',
  },
};

export const Toggle: Story = {
  render(args) {
    const [active, { onToggle }] = useToggle();
    return <ToggleButton {...args} active={active} onClick={onToggle} />;
  },
};

export const ToggleIcon: Story = {
  render(args) {
    const [active, { onToggle }] = useToggle();
    return (
      <ToggleIconButton
        {...args}
        active={active}
        onClick={onToggle}
        icon={args.leadingIcon ?? ChatIcon}
      />
    );
  },
};

export const OnMedia: Story = {
  args: {
    color: 'media',
  },
  render(args) {
    return (
      <>
        <Button {...args} />
        <img
          src='https://images.pexels.com/photos/33585484/pexels-photo-33585484.jpeg'
          alt=''
          style={{
            position: 'fixed',
            width: '100%',
            inset: 0,
            zIndex: -1,
          }}
        />
      </>
    );
  },
};
