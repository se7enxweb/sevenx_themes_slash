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

{def $fetch_limit = 260
     $page_limit = 15
     $page_limit_navigator = 15
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $childrenNodesFinal = array()
     $child=false()
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id
     $min_votes=3
}

{* $view_parameters|attribute(show,1) *}

{if gt( $node.depth, '3')}
  {set $classes=array( 'story', 'youtube_video', 'instagram_video' )}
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


{def $startDateTimestamp=currentdate()|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)|sub(604800)
     $endDateTimestamp=currentdate()}

{*
    $parent_node_id
    $classes.0|attribute(show,1)
					    array( 'attribute' false(), 382 ),
                                                          array( 'priority', false() ),
                                                 'offset', $view_parameters.offset,
*}
{* set $children=fetch( 'content', 'list', hash( 'parent_node_id', $node.node_id,
                                                 'class_filter_type', 'exclude',
                                                 'class_filter_array', $classes,
      						 'sort_by', array( 'attribute', false(), 382 ),
                                                 'limit', $fetch_limit ) ) *}

{* $start - *}
{* Fetch larger batch from the beginning to ensure proper sorting across pages *}
{*					       'attribute_filter', array( array( 'published', '>=', $startDateTimestamp ),
					                                  array( 'published', '<', $endDateTimestamp ) ), *}
{set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
					       'depth', 10,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
					       'sort_by', array( 
                                                          array( 'published', false() ) ),
                                               'limit', $fetch_limit ) )
     $children_count=fetch( content, 'list_count', hash( 'parent_node_id', $parent_node_id,
                                                         'depth', 10,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}


{* $children|attribute(show,1) *}
{* $children_count|attribute(show,1) *}

{* Start processing children to sort by votes *}
{* every vote count of the list in one query (sevenx_slash) *}
{def $slash_counts=$children|slash_digg_counts}
{foreach $children as $index => $child}
  {* <b>{$index}</b> *}
  {set $total_diggs=first_set( $slash_counts[$child.contentobject_id], 0 )}

  {if $total_diggs|ge($min_votes)}
    {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child ) )}
  {/if}

{*if $index|eq($fetch_limit)}{break}{/if *}
{/foreach}

{if $view_parameters.dir|eq(1)}
  {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)|reverse}
{else}
  {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)}
{/if}

{* Count filtered items and calculate pagination *}
{def $filtered_total=$childrenNodes|count
     $current_offset=first_set($view_parameters.offset, 0)
     $start_index=$current_offset
     $end_index=min(sum($current_offset, $page_limit_navigator), $filtered_total)}

{* Take items from start_index to end_index for this page *}
{def $loop_index=$start_index}
{while lt($loop_index, $end_index)}
  {if is_set($childrenNodes[$loop_index])}
    {set $child=$childrenNodes[$loop_index]
         $childrenNodesFinal=$childrenNodesFinal|append( array( $child[0], $child ) )}
  {/if}
  {set $loop_index=sum($loop_index, 1)}
{/while}
{undef $loop_index}

{undef $start_index $end_index}

{if $view_parameters.dir|eq(1)}
  {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|reverse|array_values}
{else}
  {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|array_values}
{/if}

{* $childrenNodesFinal|attribute(show,2) *}

{* $childrenNodesFinal[0]|attribute(show,1})
{$childrenNodesFinal[0][1]|attribute(show,1) *}

{* $children_count|attribute(show,1) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="container">
  <div class="main-wrap has-rail-right">
    <div class="main-content">
      <div id="firehose" class="nothumbs">
        <!-- WIT -->
        <div id="articles"></div>
        
                {include name=navigator
                         uri='design:navigator/slashdot.tpl'
                         page_uri=$node.url_alias
                         item_count=$filtered_total
                         view_parameters=$view_parameters
                         item_limit=$page_limit_navigator}
        <div id="firehoselist" class="fhroot row">
          {* Articles will be rendered here via node_view_gui in line view mode *}

                {* Render articles based on node depth *}
                {if gt( $node.depth, '1')}
                  {if $childrenNodesFinal|count}
                    {foreach $childrenNodesFinal as $child}
                      {node_view_gui view=line content_node=$child[1][1] current_node=$node diggs=first_set( $slash_counts[$child[1][1].contentobject_id], 0 )}
                      {delimiter}
                      {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                      {/delimiter}
                    {/foreach}
                  {else}
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                    No stories have been voted to the homepage yet.
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                  {/if}
                {else}
                  {if $childrenNodesFinal|count}
                    {foreach $childrenNodesFinal as $child}
                      {node_view_gui view=line content_node=$child[1][1] current_node=$node diggs=first_set( $slash_counts[$child[1][1].contentobject_id], 0 )}
                      {delimiter}
                      {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                      {/delimiter}
                    {/foreach}
                  {/if}
                {/if}

                {* Bottom Pagination *}
                {include name=navigator
                         uri='design:navigator/slashdot.tpl'
                         page_uri=$node.url_alias
                         item_count=$filtered_total
                         view_parameters=$view_parameters
                         item_limit=$page_limit_navigator
                         position='bottom'}

{undef $filtered_total $current_offset}

        </div>{* End firehoselist *}
      </div>{* End firehose *}
    </div>{* End main-content *}
  </div>{* End main-wrap *}
</div>{* End container *}
{/cache-block}
