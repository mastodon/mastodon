import classNames from 'classnames';

import classes from './styles.module.scss';

export const Conceal: React.FC<
  {
    active: boolean;
    activeClassName?: string;
    /** Add scaled duplicate children, to fix issues with the borders blurring into the background. */
    blurBackground?: boolean;
    blurRadius?: number;
    containerClassName?: string;
    controls?: React.ReactNode;
    controlsClassName?: string;
  } & React.ComponentPropsWithRef<'div'>
> = ({
  active,
  activeClassName,
  blurBackground = false,
  blurRadius = 20,
  children,
  className,
  containerClassName,
  controls,
  controlsClassName,
  ...restProps
}) => {
  const containerStyle = {
    ['--blur-radius']: `${blurRadius}px`,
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
        style={containerStyle}
        inert={active}
      >
        {children}

        {active && blurBackground && (
          <div className={classes.background}>{children}</div>
        )}
      </div>
      {controls && (
        <div className={classNames(controlsClassName, classes.controls)}>
          {controls}
        </div>
      )}
    </div>
  );
};
