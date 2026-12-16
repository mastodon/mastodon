export function getIsSystemTheme() {
  const { systemTheme } = document.documentElement.dataset;
  return systemTheme === 'true';
}

export function isDarkMode() {
  const { colorScheme } = document.documentElement.dataset;
  return colorScheme === 'dark';
}

export function setThemeColorMetaTag() {
  const metaTag = document.querySelector('meta[name="theme-color"]');
  const rootStyles = getComputedStyle(document.documentElement);
  const value = rootStyles.getPropertyValue('--color-bg-desktop');

  metaTag?.setAttribute('content', value);
}
