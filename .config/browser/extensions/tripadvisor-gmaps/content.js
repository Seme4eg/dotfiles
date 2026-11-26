(() => {
  const MARK = 'data-gmaps';

  // Collect name -> {geo, address} from every JSON-LD block on the page.
  function ldPlaces() {
    const places = new Map();
    const walk = (o) => {
      if (!o || typeof o !== 'object') return;
      if (Array.isArray(o)) return o.forEach(walk);
      if (o.name && (o.geo?.latitude || o.address)) {
        const a = o.address;
        places.set(norm(o.name), {
          name: o.name,
          lat: o.geo?.latitude,
          lng: o.geo?.longitude,
          address: typeof a === 'string' ? a
            : a && [a.streetAddress, a.addressLocality, a.addressCountry?.name || a.addressCountry].filter(Boolean).join(', '),
        });
      }
      Object.values(o).forEach(walk);
    };
    for (const s of document.querySelectorAll('script[type="application/ld+json"]')) {
      try { walk(JSON.parse(s.textContent)); } catch {}
    }
    return places;
  }

  const norm = (s) => s.toLowerCase().replace(/\s+/g, ' ').trim();

  // ".../Attraction_Review-g294217-d311573-Reviews-Victoria_Peak-Hong_Kong.html" -> "Hong Kong"
  function cityFromUrl(url) {
    const m = url.match(/-Reviews-(?:.*-)?([^-/]+)\.html/);
    return m ? decodeURIComponent(m[1]).replace(/_/g, ' ') : '';
  }

  function mapsUrl(name, city, place) {
    if (place?.lat && place?.lng)
      return `https://www.google.com/maps/search/${encodeURIComponent(name)}/@${place.lat},${place.lng},17z`;
    const q = [name, place?.address || city].filter(Boolean).join(', ');
    return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(q)}`;
  }

  function makeLink(href, style) {
    const a = document.createElement('a');
    a.href = href;
    a.target = '_blank';
    a.textContent = '📍 Maps';
    a.setAttribute(MARK, '');
    a.style.cssText = 'display:inline-block;padding:2px 8px;border-radius:12px;background:#1a73e8;color:#fff;'
      + 'font:600 12px/18px sans-serif;text-decoration:none;' + (style || '');
    // Plain left click: reuse an open Maps tab via the background worker.
    // Modified/middle clicks keep normal link behavior.
    a.addEventListener('click', (e) => {
      e.stopPropagation();
      if (e.button || e.ctrlKey || e.metaKey || e.shiftKey || e.altKey) return;
      e.preventDefault();
      chrome.runtime.sendMessage({ url: a.href }).catch(() => {});
    });
    return a;
  }

  // List pages: one link per card, next to the title.
  function scanCards(places) {
    for (const card of document.querySelectorAll('[data-automation="cardWrapper"]')) {
      if (card.querySelector(`[${MARK}]`)) continue;
      const h3 = card.querySelector('h3');
      const titleLink = h3?.closest('a[href*="_Review-"]');
      if (!titleLink) continue;
      const name = h3.textContent.replace(/^\s*\d+\.\s*/, '').trim();
      const href = mapsUrl(name, cityFromUrl(titleLink.href), places.get(norm(name)));
      titleLink.after(makeLink(href, 'margin:4px 0;'));
    }
  }

  // Place pages: one floating button.
  function scanPlace(places) {
    let btn = document.getElementById('gmaps-float');
    if (!/_Review-/.test(location.pathname)) return btn?.remove();
    const name = document.querySelector('h1')?.textContent.trim();
    if (!name) return;
    const href = mapsUrl(name, cityFromUrl(location.pathname), places.get(norm(name)));
    if (!btn) {
      btn = makeLink(href, 'position:fixed;left:16px;bottom:16px;z-index:2147483647;padding:8px 14px;font-size:14px;box-shadow:0 2px 8px #0005;');
      btn.id = 'gmaps-float';
      document.body.append(btn);
    }
    btn.href = href;
  }

  function scan() {
    const places = ldPlaces();
    scanCards(places);
    scanPlace(places);
  }

  // TripAdvisor is a SPA: rescan on DOM changes (debounced).
  let t;
  new MutationObserver(() => { clearTimeout(t); t = setTimeout(scan, 300); })
    .observe(document.body, { childList: true, subtree: true });
  scan();
})();
