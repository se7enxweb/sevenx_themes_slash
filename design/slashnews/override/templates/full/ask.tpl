{* Category - Ask View Template - Full view *}

{* the same page for every anonymous reader: kept 5 minutes; signed-in readers get their own header links and
   vote buttons (pagelayout), so their pages are never kept in a copy shared by a role *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}0{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}

{def $childNodes = array()}
{def $fetch_limit = 460
     $page_limit = 800
     $page_limit_navigator = 6
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $children_count = 0
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.parent.node_id
     $child=false()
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
                                                 'attribute_filter', array( array( 'story/title', 'like', '*7x*' ) ),
      						 'sort_by', array( 'attribute', false(), 382 ),
                                                 'limit', $fetch_limit ) )*}

{set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
                                               'depth', 10,
                                               'attribute_filter', array( array( 'story/title', 'like', '*Ask SlashNews*' ) ),
					       'sort_by', array( array( 'attribute' false(), 382 ),
                                                          array( 'priority', false() ),
                                                          array( 'published', true() ) ),
                                               'limit', $page_limit ) )
     $children_count=fetch( content, 'list_count', hash( 'parent_node_id', $parent_node_id,
                                               	   	 'depth', 10,
                                               		 'attribute_filter', array( array( 'story/title', 'like', '*Ask SlashNews*' ) ),
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}
{* $children_count|attribute(show,1) *}

{* Build sorted array by vote count *}
{def $loop_index=0}
{* every vote count of the list in one query (sevenx_slash) *}
{def $slash_counts=$children|slash_digg_counts}
{while lt($loop_index, count($children))}
  {set $child=$children[$loop_index]}
  {set $total_diggs=first_set( $slash_counts[$child.contentobject_id], 0 )}
  {if is_set($child)}
    {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child ) )}
  {/if}
  {set $loop_index=sum($loop_index, 1)}
{/while}
{undef $loop_index}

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

        <div style="margin-bottom: 1rem; margin-top: 1rem;">
          <div class="attribute-header">
            <h1>{attribute_view_gui attribute=$node.data_map.name}</h1>
          </div>

          {if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if $node.object.data_map.short_description.has_content}
              <div class="attribute-short">
                {attribute_view_gui attribute=$node.data_map.short_description}
              </div>
            {/if}
          {/if}

          {if $node.object.data_map.description.has_content}
            <div class="attribute-long">
              {attribute_view_gui attribute=$node.data_map.description}
            </div>
          {/if}
        </div>

        <div class="section-header">
          <h2 class="section-title alt">Direction:
            <a style="text-decoration: underline;" href={concat($node.url_alias,'/(dir)/1')|ezurl}>upcoming</a> and
            <a style="text-decoration: underline;" href={concat($node.url_alias,'/(dir)/0')|ezurl}>top</a> or go
            back to read the <a style="text-decoration: underline;" href={"/"|ezurl()}>home page</a>
          </h2>
          {def $rssfeed_uri = 'all'
            $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
            $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
          <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
            <img src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}"
              title="{$rssfeed_alt_text}" width="24" height="24" />
          </a>
        </div>

        {* Story List *}
        {def $page_count=ceil(div($children_count, $page_limit_navigator))
             $current_offset=first_set($view_parameters.offset, 0)
             $prev_offset=sub($current_offset, $page_limit_navigator)
             $next_offset=sum($current_offset, $page_limit_navigator)
             $has_more_items=$next_offset|lt($children_count)
             $dir_param=cond($view_parameters.dir, concat('/(dir)/', $view_parameters.dir), '')}
        
        <div id="firehoselist" class="fhroot row">
          {if $childrenNodes|count}
            {def $start_index=$current_offset
                 $end_index=min(sum($current_offset, $page_limit_navigator), count($childrenNodes))}
            
            {while lt($start_index, $end_index)}
              {if is_set($childrenNodes[$start_index])}
                {def $child_data=$childrenNodes[$start_index]}
                {node_view_gui view=line content_node=$child_data[1] current_node=$node diggs=first_set( $slash_counts[$child_data[1].contentobject_id], 0 )}
                {undef $child_data}
              {/if}
              {set $start_index=sum($start_index, 1)}
            {/while}
            
            {undef $start_index $end_index}
          {/if}
        </div>

        {* Bottom Pagination *}
        {if $childrenNodes|count}
        <div class="row">
          <div class="paginate" id="fh-pag-div-bottom">
            <div class="menu2" id="fh-paginate-bottom">
              
              {* Newer/Previous button *}
              {if $current_offset|gt(0)}
                {if $prev_offset|le(0)}
                  <a class="prevnextbutact" href={concat($node.url_alias,$dir_param)|ezurl}>&laquo; Newer</a>
                {else}
                  <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$prev_offset,$dir_param)|ezurl}>&laquo; Newer</a>
                {/if}
              {else}
                <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">&laquo; Newer</a>
              {/if}
              
              {* Page numbers *}
              {def $page_num=0}
              {while lt($page_num, $page_count)}
                {def $page_offset=mul($page_num, $page_limit_navigator)
                     $display_num=sum($page_num, 1)}
                {if eq($page_offset, $current_offset)}
                  <span class="active">{$display_num}</span>
                {else}
                  {if eq($page_offset, 0)}
                    <a href={concat($node.url_alias,$dir_param)|ezurl}>{$display_num}</a>
                  {else}
                    <a href={concat($node.url_alias,'/(offset)/',$page_offset,$dir_param)|ezurl}>{$display_num}</a>
                  {/if}
                {/if}
                {undef $page_offset $display_num}
                {set $page_num=sum($page_num, 1)}
              {/while}
              {undef $page_num}
              
              {* Older/Next button *}
              {if $has_more_items}
                <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$next_offset,$dir_param)|ezurl}>Older &raquo;</a>
              {else}
                <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">Older &raquo;</a>
              {/if}
              
            </div>
          </div>
        </div>
        {undef $page_count $current_offset $prev_offset $next_offset $has_more_items $dir_param}
        {/if}

        <div class="notice-more" style="padding-top: 1rem;">
          Looking for more? Try submitting a new story to SlashNews' <a href="/c">categories</a> section
          which will appear in the <a href="/all/(dir)/1">upcoming</a> section for voting to begin!
        </div>

      </div>
    </div>
  </div>
</div>