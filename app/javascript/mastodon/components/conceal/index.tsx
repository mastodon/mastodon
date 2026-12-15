import { useCallback, useRef, useState } from 'react';

import classNames from 'classnames';

import { useResizeObserver } from '@react-aria/utils';

import classes from './styles.module.scss';

export const Conceal: React.FC<
  {
    active: boolean;
    activeClassName?: string;
    blurRadius?: number;
    containerClassName?: string;
    controls?: React.ReactNode;
    controlsClassName?: string;
  } & React.ComponentPropsWithRef<'div'>
> = ({
  active,
  activeClassName,
  blurRadius = 20,
  children,
  className,
  containerClassName,
  controls,
  controlsClassName,
  ...restProps
}) => {
  const [size, setSize] = useState<number>(); // Minimum of width or height.
  const containerRef = useRef<HTMLDivElement>(null);
  const onResize = useCallback(() => {
    if (!containerRef.current) {
      return;
    }
    const { width, height } = containerRef.current.getBoundingClientRect();
    setSize(Math.min(width, height));
  }, []);

  useResizeObserver({ ref: containerRef, onResize });

  const containerStyle = {
    ['--blur-radius']: `${blurRadius}px`,
    // Calculate the scale based on blur radius and dimensions, which avoids bleeding.
    ['--blur-scale']: size ? 1 + (2 * blurRadius) / size : 1.05,
  } as React.CSSProperties;

  return (
    <div
      className={classNames(
        className,
        classes.root,
        active && classes.active,
        active && activeClassName,
      )}
      {...restProps}
    >
      <div
        className={classNames(
          containerClassName,
          classes.container,
          active && classes.concealed,
        )}
        ref={containerRef}
        style={containerStyle}
        inert={active}
      >
        {children}
      </div>
      {controls && (
        <div className={classNames(controlsClassName, classes.controls)}>
          {controls}
        </div>
      )}
    </div>
  );
};
