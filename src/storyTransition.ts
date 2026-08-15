// Flags the next View Transition as a story-to-story navigation, so it
// picks up the slower, more deliberate crossfade defined in index.css
// (see "Story transitions") instead of the fast, uniform --duration-page
// used for everything else (chapter-to-chapter nav, tab switches, ...).
// Call this from a Link's onClick, synchronously, before react-router's
// own viewTransition logic runs — the browser reads [data-vt] on
// document.documentElement when it snapshots the outgoing page, so the
// attribute has to already be there by then, not set after the fact.
//
// Cleared on a timer rather than via the transition's own finished
// promise: react-router owns the actual startViewTransition() call
// internally, so there's no handle to that promise from here, and a
// broad timer well past the animation's own duration is simpler than
// re-deriving it.
export function markStoryTransition() {
  document.documentElement.dataset.vt = "story";
  window.setTimeout(() => {
    if (document.documentElement.dataset.vt === "story") {
      delete document.documentElement.dataset.vt;
    }
  }, 1000);
}
