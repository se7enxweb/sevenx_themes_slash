# sevenx_themes_slash

The slashnews design of **slash**, the free and open source social news engine that runs
[slashnews.earth](https://slashnews.earth/). Project portal: [project.slashnews.earth](https://project.slashnews.earth/).

A news-for-nerds front end for [Exponential](https://exponential.earth/) 6.0.15 on top of the
[diggClone](https://clone.digg.one/) engine: recent and firehose lists, popular, all, past (day by day), Ask, Show,
a site-wide comment stream, categories, member pages, rotating quotes, and a light and dark mode.

## Install

Most sites get it with the distribution [se7enxweb/slash](https://github.com/se7enxweb/slash). On its own:

    composer require se7enxweb/sevenx_themes_slash

Then activate the extension and use the design in your siteaccess:

    [ExtensionSettings]
    ActiveExtensions[]=sevenx_slash
    ActiveExtensions[]=sevenx_themes_slash

    [DesignSettings]
    SiteDesign=slashnews
    AdditionalSiteDesignList[]=digg
    AdditionalSiteDesignList[]=ezwebin
    AdditionalSiteDesignList[]=standard
    AdditionalSiteDesignList[]=base

## Caching for signed-in members

Every page is built from cache-blocks that are shared by all readers with the same roles; nothing is cached per
member. What differs per member is added on every request outside them: the member's own header links
(`parts/user_access.tpl`) and the state of the vote buttons. The vote widget writes both of its forms, and the
pagelayout keeps the one that fits the reader with `{$module_result.content|slash_vote_state}` (sevenx_slash, one query
per page). Story lists read all their vote counts with one query (`$children|slash_digg_counts`).

- story lists (front page, popular, past, upcoming, categories): one block per page and set of roles, renewed by
  every vote, by new content and after an hour;
- each story line: two blocks (all but the "hours ago"), keyed on the story, its comments and its vote count, kept
  for an hour whatever else is published;
- each category of the category list: one block, renewed when something below it is published.

## Requirements

Exponential 6.0.15, PHP 8.0 to 8.5, se7enxweb/sevenx_slash, se7enxweb/sevenx_diggclone 1.1.33 or newer and
se7enxweb/sevenx_digg 1.1.9 or newer.

## License

GNU General Public License v2.0 or (at your option) any later version. Copyright 7x. See [LICENSE](LICENSE).
