import type { Meta, StoryObj } from '@storybook/react-vite';

import { useToggle } from '@/mastodon/hooks/useToggle';

import { Button } from '../button';

import { Conceal } from '.';

const style = {
  maxWidth: 'calc(100vw - 60px)',
  maxHeight: 'calc(100vh - 60px)',
} satisfies React.CSSProperties;

const meta = {
  component: Conceal,
  title: 'Components/Conceal',
  args: {
    active: true,
    blurBackground: true,
    blurRadius: 20,
  },
  argTypes: {
    blurBackground: {
      control: 'boolean',
    },
    blurRadius: {
      control: { type: 'range', min: 1, max: 50 },
    },
  },
  render(props) {
    return (
      <Conceal {...props} style={style}>
        <img
          src='https://cataas.com/cat/bYBTjiFUqjUPIBUD'
          width='1280'
          height='964'
          alt=''
        />
      </Conceal>
    );
  },
} satisfies Meta<typeof Conceal>;

export default meta;

type Story = StoryObj<typeof meta>;

export const Plain: Story = {};

export const Controls: Story = {
  render({ active, ...props }) {
    const [isActive, { onToggle }] = useToggle(active);

    return (
      <Conceal
        active={isActive}
        controls={
          <Button variant='solid' onClick={onToggle}>
            {isActive ? 'Show' : 'Hide'}
          </Button>
        }
        style={style}
        {...props}
      >
        <img
          src='https://cataas.com/cat/bYBTjiFUqjUPIBUD'
          width='1280'
          height='964'
          alt=''
        />
      </Conceal>
    );
  },
};
