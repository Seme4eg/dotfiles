// Load the URL in an open Google Maps tab (most recently used, preferring the
// sender's window) and focus it; open a new tab next to the sender if none.
chrome.runtime.onMessage.addListener(async ({ url }, sender) => {
  const from = sender.tab;
  const tabs = await chrome.tabs.query({ url: 'https://www.google.com/maps*' });
  tabs.sort((a, b) =>
    (b.windowId === from.windowId) - (a.windowId === from.windowId) || b.lastAccessed - a.lastAccessed);
  const tab = tabs[0];
  if (tab) {
    await chrome.tabs.update(tab.id, { url, active: true });
    await chrome.windows.update(tab.windowId, { focused: true });
  } else {
    await chrome.tabs.create({ url, index: from.index + 1, openerTabId: from.id, windowId: from.windowId });
  }
});
