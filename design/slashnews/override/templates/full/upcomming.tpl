{* Category - Upcoming View Template - Full view *}

{* the same page for every anonymous reader: kept 5 minutes; signed-in readers get their own header links and
   vote buttons (pagelayout), so their pages are never kept in a copy shared by a role *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}0{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}

{* One copy of this list per page and per set of roles (never per member: the vote widget is the same for every
   reader and the pagelayout fits it to the reader); renewed by every vote, by new content and after an hour. *}
{cache-block keys=array( 'slash-list', $node.node_id, $view_parameters.offset|int, $view_parameters.dir,
                         concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';',
                                 fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ) ),
                         fetch( 'contextual', 'vote_version' ) ) cache_ttl=3600}

{def $childNodes = array()}
{def $fetch_limit = 460
     $page_limit = 800
     $page_limit_navigator = 10
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $children_count = 0
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id
     $child=false()
     $total_index=false()
     $counter=false()
}

{if gt( $node.depth, '3')}
  {set $classes=array( 'story', 'youtube_video' )}
{/if}

{if $node.node_id|eq( 687 )}
  {set $parent_node_id=687}
{elseif $node.node_id|eq( 277 )}
  {set $parent_node_id=687}
{elseif $node.node_id|eq( 709 )}
  {set $parent_node_id=687}
{elseif $node.node_id|eq( 707 )}
  {set $parent_node_id=687}
{/if}

{* $parent_node_id *}
{* $classes.0|attribute(show,1) *}
{* set $children=fetch( 'content', 'list', hash( 'parent_node_id', $node.node_id,
                                                 'offset', $view_parameters.offset,
                                                 'class_filter_type', 'exclude',
                                                 'class_filter_array', $classes,
      						 'sort_by', array( 'attribute', false(), 382 ),
                                                 'limit', $fetch_limit ) )*}

{set $children=fetch( 'content', 'tree', hash( 'parent_node_id', $parent_node_id,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
					       'sort_by', array( array( 'attribute' false(), 382 ),
                                                          array( 'priority', false() ),
                                                          array( 'published', true() ) ),
                                               'limit', $page_limit ) )
     $children_count=fetch( content, 'tree_count', hash( 'parent_node_id', $parent_node_id,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}
{* $children_count|attribute(show,1) *}

{if $view_parameters.offset|ne('' )}
  {def $start=$view_parameters.offset
                               $end=$start|sum(9)}
{else}
  {def $start=0
                               $end=$start|sum(10)}
{/if}
{* every vote count of the list in one query (sevenx_slash) *}
{def $slash_counts=$children|slash_digg_counts}

{for $start to $end as $index}
  {set $child=$children[$index]}
  {* <b>{$index}-{$child.url_alias}</b><hr> *}
  {set $total_diggs=first_set( $slash_counts[$child.contentobject_id], 0 )}
  {if is_set($child)}
    {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child ) )}
  {/if}
  {if $index|eq($fetch_limit)}{break}{/if}
{/for}

{if $view_parameters.dir|eq(1)}
  {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)|reverse}
{else}
  {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)}
{/if}
{* $children_count|attribute(show,1) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="container">
  <div class="main-wrap has-rail-right">
    <div class="main-content">
      <div id="firehose" class="nothumbs">
        <div id="firehoselist" class="fhroot row">

            {* <b> {if $node.depth|gt(2)}submit{else}nosubmit-{$node.depth}{/if} </b><hr> *}
            {* <div class="attribute-header">
            <h1>{attribute_view_gui attribute=$node.data_map.name}</h1>
        </div> *}

            {* include uri='design:parts/page_nav_sidebar.tpl' current_node=$node *}

            {* {if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
              {if $node.object.data_map.short_description.has_content}
                <div class="attribute-short">
                  {attribute_view_gui attribute=$node.data_map.short_description}
                </div>
              {/if}
            {/if} *}

            {if $node.object.data_map.description.has_content}
              <div class="attribute-long">
                {attribute_view_gui attribute=$node.data_map.description}
              </div>
            {/if}

            <div class="category-atom-feed">
              {* def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
             $rssfeed = $rssfeedlist.0
             $has_rssfeed = is_object( $rssfeed ) *}
              {* if $has_rssfeed}
             {def $rssfeed_uri = $rssfeed.access_url
                  $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
             $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
             <div id="rssBanner">
                 <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}"><img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}"></a>
             </div>
        {/if *}




              {if $node.object.data_map.show_children.data_int}
                  {* <div class="section-header">
                    <h2 class="section-title alt">
                      Direction:
                        <a
                        style="text-decoration: underline;" href={concat($node.url_alias,'/(dir)/1')|ezurl}
                        class="link">upcoming</a> and
                      <a style="text-decoration: underline;" href={concat($node.url_alias,'/(dir)/0')|ezurl}>top</a> or go
                      back to read the <a class="link" href={"/"|ezurl()}>home page</a>
                    </h2>
                    {def $rssfeed_uri = 'all'
                         $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
                         $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
                    <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
                      <img src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}"
                        title="{$rssfeed_alt_text}" width="24" height="24" />
                    </a>
                  </div> *}

                  {* Top Pagination *}
                  {include name=navigator
                           uri='design:navigator/slashdot.tpl'
                           page_uri=$node.url_alias
                           item_count=$children_count
                           view_parameters=$view_parameters
                           item_limit=$page_limit_navigator
                           reverse_order=true()}

                  {if $view_parameters.dir|eq('0')}
                    {if $view_parameters.offset|ne('')}
                      {set $total_index=$counter|sum($view_parameters.offset)|sum(1)
                                                                                      $counter=1}
                    {else}
                      {set $total_index=$counter|sum($view_parameters.offset)|sum(1)
                                                                                      $counter=1}
                    {/if}
                    {* set $total_index=$children_count|sub($index|sum($view_parameters.offset) *}
                  {else}
                    {set $total_index=$children_count|sum(2)|sub(1)|sub($view_parameters.offset)
                                                             $counter=0}
                    {if $view_parameters.offset|ne('')}
                      {set $total_index=$children_count|sub(1)|sub($view_parameters.offset)
                                                                                     $counter=0}
                    {else}
                      {set $total_index=$children_count|sub($view_parameters.offset)
                                                                                     $counter=0}
                    {/if}
                  {/if}

                  {if gt( $node.depth, '1')}
                    {if $children_count}
                      {foreach $childrenNodes as $index => $child}
                        {if and( $total_index|ge(0), $counter|le($page_limit_navigator) )}
                          {node_view_gui view=line content_node=$child[1] current_node=$node index=$total_index diggs=first_set( $slash_counts[$child[1].contentobject_id], 0 )}
                        {/if}

                        {delimiter}
                        {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                        {/delimiter}

                        {if $view_parameters.dir|eq('0')}
                          {if $view_parameters.offset|ne('')}
                            {set $counter=$counter|inc
                                                                                                                                                                  $total_index=$total_index|inc}
                          {else}
                            {set $counter=$counter|inc
                                                                                                                                                	          $total_index=$counter}
                          {/if}
                        {else}
                          {set $counter=$counter|inc
                                                                                                                        	        $total_index=$total_index|dec}
                        {/if}
                      {/foreach}
                    {/if}
                  {else}
                    {if $children_count}
                      {foreach $children as $index => $child}
                        {node_view_gui view=line content_node=$child current_node=$node index=$index diggs=first_set( $slash_counts[$child.contentobject_id], 0 )}
                        {delimiter}
                        {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                        {/delimiter}
                      {/foreach}
                    {/if}
                  {/if}

                <div class="notice-more" style="padding-top: 1rem;">
                  Looking for more? Try submitting a new story to Slash News's <a href="/c">categories</a> section
                which will apear in the <a href="/all/(dir)/1">upcoming</a> section for voting to begin!
                </div>

              </div>{* End category-atom-feed *}

              {/if}
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
{/cache-block}
