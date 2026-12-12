# Changelog of sevenx_themes_slash

## 0.0.1.0 (2026-12-12)

The first release of sevenx_themes_slash, the slashnews design of slash, the free social news engine behind
[slashnews.earth](https://slashnews.earth/), for Exponential 6.0.15 with diggClone and sevenx_slash.

- Added: The slashnews design: recent and firehose lists, popular, all, past (day by day), Ask, Show, a site-wide
  comment stream, categories, member pages, rotating quotes, and a light and dark mode.
- Added: slash.css, the design's own stylesheet for layout, colors and type in light and dark, with the icons drawn
  from Font Awesome Free, in place of snc.css and snc-app.css.
- Added: A neutral picture for categories without their own image, served from the design.
- Added: slash's own icon set: favicon, touch and tile icons, the web app manifest and the theme color.
- Updated: The design links to the site it runs on: search, sign-in, feeds and the submit menu stay on the site's own
  host; the copyright line and the main feed come from slash.ini (`CopyrightHolder`, `MainFeedURL`), the legal
  page's address from `AdminEmail`.
- Updated: Pages are fast for signed-in members: shared cache-blocks per set of roles, one query for vote counts,
  the reader's vote state and header links added outside the cache; a story page is kept in two cache-blocks.
- Updated: Anonymous pages can be kept by the page cache, and story lines fetch their category once.
- Updated: Fast in the browser: YouTube videos play on click, images load lazily, Inter is served with the design,
  Google Analytics loads after the page.
- Updated: Story headers, breadcrumbs, the comment threshold slider and the feed icon fit every screen width.
- Removed: The icon font and category pictures loaded from other sites.
- Fixed: A member's profile page keeps the story descriptions inside their column.
