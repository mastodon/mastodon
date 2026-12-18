import { useCallback } from 'react';

export const useTabNavigation = () => {
  const handleKeyDown = useCallback(
    (e: React.KeyboardEvent<HTMLDivElement>) => {
      const items = Array.from(e.currentTarget.querySelectorAll('a, button'));
      const index = document.activeElement
        ? items.indexOf(document.activeElement)
        : -1;

      let element: Element | undefined;

      switch (e.key) {
        case 'ArrowLeft':
          element = items[index - 1] ?? items[items.length - 1];
          break;
        case 'ArrowRight':
          element = items[index + 1] ?? items[0];
          break;
        case ' ': {
          if (e.target instanceof HTMLElement && e.target.tagName === 'A') {
            e.target.click();
          }
          break;
        }
      }

      if (element && element instanceof HTMLElement) {
        element.focus();
        e.preventDefault();
        e.stopPropagation();
      }
    },
    [],
  );

  return { onKeyDown: handleKeyDown };
};
