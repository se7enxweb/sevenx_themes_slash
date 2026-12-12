# Changelog of sevenx_themes_slash

## Unreleased

- Added: Hover preloading for anonymous visitors with the browser's Speculation Rules API. The pagelayout of the
  slashnews design includes `design:page_head_speculation_rules.tpl`, which writes a `<script type="speculationrules">`
  block from `site.ini [SpeculationSettings]` (Enabled, Mode prefetch or prerender, Eagerness, ExcludeSiteAccesses[],
  ExcludePaths[], ExcludeSelectors[]): the browser loads a site link while the pointer rests on it, so the click shows a
  page that is already there. Same-origin links only; never sign-in, sign-out, user, edit, action, vote, digg, collect,
  download, layout or admin links, links with a query string, in a form, with an onclick, rel=nofollow or
  data-no-prefetch; never for signed-in members. Off until a siteaccess sets `Enabled=true`. The template writes the
  same rule set as the kernel's `{speculation_rules()}` (Exponential 6.0.15), so it also works on an older kernel.

## 0.0.1.2 (2026-12-12)

- Fixed: The slashnews design works on phones, tablets and at 200 % zoom. From 1023 px down the header is in rows (the
  logo with the member's links, the site links as 44 px tiles, the search across the width), every tap target (vote
  and discussion buttons, comment counts, category pictures, story titles and source links, paging, breadcrumbs,
  moderation and comment controls, footer links) is at least 44 x 44 px with 8 px between them, story titles use the
  width, story text is readable (0.9 rem, following the font size setting), content has 16 px on the sides, the
  comment counters no longer overlap the threshold slider, and the settings and back-to-top buttons sit at the
  bottom right instead of over the paging. Wider screens keep the desktop look.
- Fixed: Story titles fall back to a sans-serif font where Arial is missing (Android showed them in a serif font).
- Fixed: In dark mode the comment list and the fine print above it lose the white box behind their light text, and
  the byline's time and department are readable.
- Fixed: A comment's line view reads the diggs attribute only where the comment class has it (it logged "No such
  attribute" for every comment), and shows each reply once: an unclosed {default} and a stray {else} made two loops
  render the replies, so one appeared twice and the first could be left out.

## 0.0.1.1 (2026-12-12)

- Fixed: The footer's link list (FAQ to Credits) is one line of small links again; 0.0.1.0 showed it in 45 px type,
  one link per line, on every page.
- Fixed: A member's submissions and upvoted links work for every member. Members without the old category and folder
  below their profile (every member of a new installation) got a 404; the profile now lists the member's submitted or
  upvoted stories itself (/(stories)/submitted, /(stories)/upvoted), with paging.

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
