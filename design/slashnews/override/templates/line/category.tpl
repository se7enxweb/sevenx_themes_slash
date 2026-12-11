{* Category - Line view *}

<div class="content-view-line">
    <div class="class-category">

        <h3><a class="link underlined" href={$node.url_alias|ezurl}>{$node.name|wash()}</a></h3>

       {section show=$node.data_map.short_description.content.is_empty|not}
        <div class="attribute-short rich-text">
        {attribute_view_gui attribute=$node.data_map.short_description}
        </div>
       {/section}

       {def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
          $rssfeed = $rssfeedlist.0
          $has_rssfeed = is_object( $rssfeed )}
       {if $has_rssfeed}
         {def $rssfeed_uri = $rssfeed.access_url
              $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
              $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
         <div class="rss-icon-wrap" style="margin-top: 0.5rem;">
           <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
             <img src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" />
           </a>
         </div>
       {/if}
    </div>
</div>
