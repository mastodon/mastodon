declare namespace React {
  interface IframeHTMLAttributes<T> extends HTMLAttributes<T> {
    /** See: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/IFrame_credentialless */
    credentialless?: boolean;
  }
}
