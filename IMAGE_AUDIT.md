# SERENVIA image audit

## Fragrance image correction

- Replaced the unverified Unsplash photo ID `photo-1595425970377-c9703cf48b6d` used by **Velvet Dusk** with `photo-1615634260167-c8cdede054de`.
- Added a Fragrance-only image fallback to both product cards and product detail pages. If a Fragrance image fails to load, the page falls back to `photo-1594035910387-fea47794261f`.
- Confirmed visually that the replacement image and fallback image resolve through the Unsplash image host during this audit.
- Confirmed that the existing Santal Study, Citrus No. 02 and After the Rain image URLs resolve during this audit.

## Scope and limitations

- Product and editorial images are still served remotely from Unsplash; availability can depend on the visitor's network and the image host.
- The Fragrance fallback does not prove every external image elsewhere on the site will always load.
- JSX/JavaScript syntax validation passed. A full Vite production build was not run in this environment because the Vite package executable was not present in the available dependency directory.
