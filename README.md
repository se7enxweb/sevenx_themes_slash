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
    ActiveExtensions[]=sevenx_themes_slash

    [DesignSettings]
    SiteDesign=slashnews
    AdditionalSiteDesignList[]=digg
    AdditionalSiteDesignList[]=ezwebin
    AdditionalSiteDesignList[]=standard
    AdditionalSiteDesignList[]=base

## Requirements

Exponential 6.0.15, PHP 8.0 to 8.5, se7enxweb/sevenx_diggclone 1.1.33 or newer and se7enxweb/sevenx_digg 1.1.9 or newer.

## License

GNU General Public License v2.0 or (at your option) any later version. Copyright 7x. See [LICENSE](LICENSE).
