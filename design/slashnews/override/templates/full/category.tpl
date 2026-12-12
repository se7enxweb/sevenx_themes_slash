{* Category - Full view *}

{* the same page for every anonymous reader: kept 5 minutes; signed-in readers get their own header links and
   vote buttons (pagelayout), so their pages are never kept in a copy shared by a role *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}0{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}

{* One copy of this list per page and per set of roles (never per member: the vote widget is the same for every
   reader and the pagelayout fits it to the reader); renewed by every vote (not the category list of /c, which shows
   no votes), by new content and after an hour. *}
{cache-block keys=array( 'slash-list', $node.node_id, $view_parameters.offset|int, $view_parameters.dir,
                         concat( fetch( 'user', 'current_user' ).role_id_list|implode( ',' ), ';',
                                 fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ) ),
                         cond( eq( $node.node_id, 687 ), 'no-votes', fetch( 'contextual', 'vote_version' ) ) ) cache_ttl=3600}

{* Fetch current user for permission checks *}
{def $current_user = fetch('user', 'current_user')}

{def $fetch_limit = 260
     $page_limit = 15
     $page_limit_navigator = 15
     $classes = array( 'story', 'youtube_video', 'instagram_video' )
     $children = array()
     $childrenNodes = array()
     $childNodes = array()
     $children_count = 0
     $childrenNodesFinal = array()
     $child=false()
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id
     $start=0
     $startOffset=0
     $counterFinal=0
     $min_votes=0}

{if $view_parameters.offset}
  {if $view_parameters.offset|eq( 6 )}
    {set $start=0}
    {set $startOffset=12}
  {else}
    {set $start=$view_parameters.offset}
    {set $startOffset=$view_parameters.offset|sum( 6 )}
  {/if}
{/if}

{if gt( $node.depth, '3')}
  {set $classes=array( 'story', 'youtube_video', 'instagram_video' )}
{/if}

{if and( $node.class_identifier|eq( 'category' ) )}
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

{* Check if we're at category root level - show categories instead of stories *}
{* The /c page node_id is 687 based on the template logic above *}
{if or( eq($node.node_id, 687), eq($node.path_string, '/1/687/') )}
  {* Fetch subcategories for root /c page *}
  {set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
                                                 'depth', 1,
                                                 'class_filter_type', 'include',
                                                 'class_filter_array', array('category', 'folder'),
                                                 'sort_by', array( array( 'priority', false() ), array( 'name', false() ) ) ) )
       $children_count=$children|count}
{else}
  {* Fetch stories for subcategory pages *}
  {set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
                                                 'offset', $startOffset,
                                                 'depth', 10,
                                                 'class_filter_type', 'include',
                                                 'class_filter_array', $classes,
                                                 'sort_by', array( 
                                                            array( 'published', false() ) ),
                                                 'limit', $page_limit ) )
       $children_count=fetch( content, 'list_count', hash( 'parent_node_id', $parent_node_id,
                                                           'depth', 10,
                                                           'class_filter_type', 'include',
                                                           'class_filter_array', $classes ) )}
{/if}

{* Start processing children *}
{if or( eq($node.node_id, 687), eq($node.path_string, '/1/687/') )}
  {* Root category page - just display categories, no vote sorting needed *}
{else}
  {* Subcategory page - sort stories by votes *}
{* every vote count of the list in one query (sevenx_slash) *}
{def $slash_counts=$children|slash_digg_counts}
  {foreach $children as $index => $child}
    {set $total_diggs=first_set( $slash_counts[$child.contentobject_id], 0 )}

    {if $total_diggs|ge($min_votes)}
      {set $childrenNodes=$childrenNodes|append( array( $total_diggs, $child ) )}
    {/if}
  {/foreach}

  {if $view_parameters.dir|eq(1)}
    {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)|reverse}
  {else}
    {set $childrenNodes=$childrenNodes|arsort(SORT_NUMERIC)}
  {/if}

  {set $children_count=$childrenNodes|count}

  {for $start to $childrenNodes|count as $index}
    {if $view_parameters.offset}
      {if $view_parameters.offset|is_integer|not}
        {set $child=$childrenNodes[$counterFinal]
                           $childrenNodesFinal=$childrenNodesFinal|append( array( $child[$counterFinal].0, $child ) )}
      {/if}
    {else}
      {if $index|le($page_limit_navigator)}
        {set $child=$childrenNodes[$counterFinal]
                               $childrenNodesFinal=$childrenNodesFinal|append( array( $child[$counterFinal].0, $child ) )}
      {/if}
    {/if}
    {set $counterFinal=$counterFinal|sum(1)}
  {/for}

  {if $view_parameters.dir|eq(1)}
    {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|reverse|array_values}
  {else}
    {set $childrenNodesFinal=$childrenNodesFinal|arsort(SORT_NUMERIC)|array_values}
  {/if}
{/if}

<div class="container">
  <div class="main-wrap has-rail-right">
    <div class="main-content">
      <div id="firehose" class="nothumbs">
        <span id="articles"></span>

        {* Category Header with Icon - only show for subcategories, not root /c page *}
        {* if and( ne($node.node_id, 687), ne($node.path_string, '/1/687/') )}
          {if and($node.data_map.category_image.has_content, $node.data_map.category_image.content.relation_list)}
            {def $cat_hdr_img_rel = $node.data_map.category_image.content.relation_list}
            {if $cat_hdr_img_rel|count|gt(0)}
              {def $cat_hdr_img_obj = fetch('content', 'object', hash('object_id', $cat_hdr_img_rel.0.contentobject_id))}
              {if and($cat_hdr_img_obj, $cat_hdr_img_obj.data_map.image.has_content)}
                <div class="category-header-icon" style="margin: 0.25rem 0 0.5rem 0; padding: 0;">
                  <img src={$cat_hdr_img_obj.data_map.image.content.small.url|ezurl} width="{$cat_hdr_img_obj.data_map.image.content.small.width}" height="{$cat_hdr_img_obj.data_map.image.content.small.height}" alt="{$node.name|wash}" style="max-width: 48px; max-height: 48px; width: auto; height: auto; display: block;" loading="lazy" decoding="async">
                </div>
              {/if}
              {undef $cat_hdr_img_obj}
            {/if}
            {undef $cat_hdr_img_rel}
          {/if}
        {/if *}

        <div id="firehoselist" class="fhroot row">
          
                {* Render content *}
                {if or( eq($node.node_id, 687), eq($node.path_string, '/1/687/') )}
                  {* Root category page - show category list *}
                  {if $children_count}
                    <div class="category-list" style="padding: 2rem 0;">
                      {foreach $children as $child}
                        {* one block per category: its story count changes only when something below it is published
                           (modified_subnode), its submit button with the reader's roles *}
                        {cache-block keys=array( 'slash-category-item', $child.node_id, $child.modified_subnode, $child.object.modified, $current_user.is_logged_in,
                                                 $current_user.role_id_list|implode( ',' ), $current_user.limited_assignment_value_list|implode( ',' ) ) ignore_content_expiry cache_ttl=3600}
                        <div class="category-item" style="border-bottom: 1px solid var(--border-accent, #ccc); padding: 1.5rem 0; margin-bottom: 1rem; display: flex; flex-wrap: wrap; align-items: flex-start; gap: 1rem; max-width: 100%;">
                          <div class="category-icon" style="flex-shrink: 0; margin-top: 0.25rem; width: 64px; height: 64px; display: flex; align-items: center; justify-content: center;">
                            <a href={$child.url_alias|ezurl} style="display: block; width: 64px; height: 64px;">
                              {* Display the dynamic category image from object relation *}
                              {def $cat_img_shown = false()}
                              {if and($child.data_map.category_image.has_content, $child.data_map.category_image.content.relation_list)}
                                {def $cat_img_relations = $child.data_map.category_image.content.relation_list}
                                {if $cat_img_relations|count|gt(0)}
                                  {def $cat_img_obj = fetch('content', 'object', hash('object_id', $cat_img_relations.0.contentobject_id))}
                                  {if and($cat_img_obj, $cat_img_obj.data_map.image.has_content)}
                                    <img src={$cat_img_obj.data_map.image.content.medium.url|ezurl} width="{$cat_img_obj.data_map.image.content.medium.width}" height="{$cat_img_obj.data_map.image.content.medium.height}" alt="{$child.name|wash}" style="max-width: 64px; max-height: 64px; width: auto; height: auto; display: block; object-fit: contain;" loading="lazy" decoding="async">
                                    {set $cat_img_shown = true()}
                                  {/if}
                                  {undef $cat_img_obj}
                                {/if}
                                {undef $cat_img_relations}
                              {/if}
                              {* Generic fallback only if no image was found *}
                              {if $cat_img_shown|not}
                                <img src={"category-default.svg"|ezimage} width="64" height="64" alt="{$child.name|wash}" title="{$child.name|wash}" style="background: #f0f0f0; border-radius: 4px; display: block;" loading="lazy" decoding="async">
                              {/if}
                              {undef $cat_img_shown}
                            </a>
                          </div>
                          <div class="category-content" style="flex: 1;">
                            <h2 style="margin: 0 0 0.5rem 0; font-size: 1.5rem;">
                              <a href={$child.url_alias|ezurl} style="color: var(--primary-color, #ff6600); text-decoration: none; font-weight: 700;">
                                {$child.name|wash}
                              </a>
                            </h2>
                          {if $child.data_map.short_description.has_content}
                            <div style="color: var(--text-secondary, #666); line-height: 1.6;">
                              {attribute_view_gui attribute=$child.data_map.short_description}
                            </div>
                          {/if}
                          {if $child.node_id|eq(828)}
                            {def $count_identifier='images'
                                 $story_count=fetch( 'content', 'list_count', hash( 'parent_node_id', $child.node_id,
                                                                                   'depth', 10,
                                                                                   'class_filter_type', 'include',
                                                                                   'class_filter_array', array('story', 'image', 'youtube_video', 'instagram_video') ) )}
                          {else}
                            {def $count_identifier='stories'
                            $story_count=fetch( 'content', 'list_count', hash( 'parent_node_id', $child.node_id,
                                                                                   'depth', 10,
                                                                                   'class_filter_type', 'include',
                                                                                   'class_filter_array', array('story', 'youtube_video', 'instagram_video') ) )}
                          {/if}
                          <div style="margin-top: 0.5rem; font-size: 0.9rem; color: var(--text-muted, #999);">
                            {$story_count} {if $story_count|eq(1)}story{else}{$count_identifier}{/if}
                          </div>
                          {undef $story_count}
                          </div>{* End category-content *}
                          {* Right-side actions: RSS icon above submit button *}
                          <div class="category-actions" style="flex-shrink: 0; margin-left: 1rem; display: flex; flex-direction: column; align-items: flex-end; gap: 0.5rem;">

                            {* RSS Feed for category *}
                            {def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $child.node_id, 'max_depth', 1 ) )
                                 $rssfeed = $rssfeedlist.0
                                 $has_rssfeed = is_object( $rssfeed )}
                            {if $has_rssfeed}
                              {def $rssfeed_uri = $rssfeed.access_url
                                   $rssfeed_alt_text = concat( "ATOM Feed. ", $child.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
                                   $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
                              <div class="rss-icon-wrap" style="text-align: center;">
                                <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
                                  <img src={"logos/brands/rss_feed_page_icon.png"|ezimage} height="30rem" width="30rem" alt="{$rssfeed_alt_text}" title="{$rssfeed_alt_text}" loading="lazy" decoding="async" />
                                </a>
                              </div>
                            {/if}

                            {* Check if submit form should be displayed *}
                            {def $show_submit = false()}
                            {if $current_user.is_logged_in}
                              {* Logged in user - check if they have create permission *}
                              {if fetch('content', 'access', hash('access', 'create', 'contentobject', $child, 'contentclass_id', '47'))}
                                {set $show_submit = true()}
                              {/if}
                            {else}
                              {* Anonymous user - show all except "news" category *}
                              {if and(ne($child.name, 'news'), ne($child.name, 'News'))}
                                {set $show_submit = true()}
                              {/if}
                            {/if}
                            {if $show_submit}
                              {* Determine class and text based on category name *}
                              {def $submit_class_id = cond(or(eq($child.name|downcase, 'images'), eq($child.name|downcase, 'image')), 31, 47)}
                              {def $submit_text = cond(or(eq($child.name|downcase, 'images'), eq($child.name|downcase, 'image')), 'Image', 'Story')}
                              <div class="category-submit" style="flex-shrink: 0; padding: 1rem 1.5rem; background: linear-gradient(135deg, #ff6600 0%, #ff8833 100%); border-radius: 8px; box-shadow: 0 4px 12px rgba(255, 102, 0, 0.3); min-width: 180px; max-width: 220px;">
                                <form id="submit-story-form-{$child.node_id}" method="post" action={'content/action'|ezurl} style="margin: 0;">
                                  <input type="hidden" name="NewButton" value="1">
                                  <input type="hidden" name="ContentNodeID" value="{$child.node_id}">
                                  <input type="hidden" name="NodeID" value="{$child.node_id}">
                                  <input type="hidden" name="ContentObjectID" value="{$child.contentobject_id}">
                                  <input type="hidden" name="ClassID" value="{$submit_class_id}">
                                  <input type="hidden" name="ViewMode" value="full">
                                  <button type="submit" style="display: block; color: white; text-decoration: none; font-weight: 700; font-size: 1rem; text-align: center; white-space: nowrap; padding: 0.5rem 0.051rem; background: transparent; border: none; cursor: pointer; transition: transform 0.2s;" onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'">
                                    ▶ Submit {$submit_text} to<br>{$child.name|wash} Now!
                                  </button>
                                </form>
                              </div>
                              {undef $submit_class_id}
                              {undef $submit_text}
                            {/if}
                            {undef $show_submit}
                          </div>

                        </div>
                        {/cache-block}
                      {/foreach}
                    </div>
                  {else}
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                    <p>No categories found.</p>
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                  {/if}
                {else}
                  {* Subcategory page - show stories *}

                  {* RSS Feed section header *}
                  {if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
                    {if $node.object.data_map.short_description.has_content}
                      {def $cat_img_rel = false()
                           $cat_img_obj = false()}
                      {if and($node.data_map.category_image.has_content, $node.data_map.category_image.content.relation_list)}
                        {def $cat_img_relations = $node.data_map.category_image.content.relation_list}
                        {if $cat_img_relations|count|gt(0)}
                          {set $cat_img_obj = fetch('content', 'object', hash('object_id', $cat_img_relations.0.contentobject_id))}
                          {if and($cat_img_obj, $cat_img_obj.data_map.image.has_content)}
                            {set $cat_img_rel = true()}
                          {/if}
                        {/if}
                        {undef $cat_img_relations}
                      {/if}

                      <div class="section-header">
                        <h2 class="section-title alt underline" {if $cat_img_rel}style="flex: 1; min-width: 0;"{/if}>
                          {attribute_view_gui attribute=$node.data_map.short_description}
                        </h2>
                        {if $cat_img_rel}
                          <div class="category-header-icon" style="flex-shrink: 0; align-self: flex-start; border: 2px solid var(--border-accent, #ccc); padding: 0.5rem; border-radius: 8px; background: #fff; box-shadow: 0 2px 8px rgba(0,0,0,0.1);">
                            <img src={$cat_img_obj.data_map.image.content.medium.url|ezurl} width="{$cat_img_obj.data_map.image.content.medium.width}" height="{$cat_img_obj.data_map.image.content.medium.height}" alt="{$node.name|wash}" style="max-width: 64px; max-height: 64px; width: auto; height: auto; display: block; object-fit: contain;" loading="lazy" decoding="async">
                          </div>
                        {/if}
                        {undef $cat_img_rel
                                $cat_img_obj}
                        {def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
                          $rssfeed = $rssfeedlist.0
                          $has_rssfeed = is_object( $rssfeed )}
                        {if $has_rssfeed}
                          {def $rssfeed_uri = $rssfeed.access_url
                               $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," category stories via dynamic ATOM Feed. Subscribe to this rss feed for notifications of new content from this category.")
                               $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
                          <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
                            <img src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}"
                              title="{$rssfeed_alt_text}" loading="lazy" decoding="async" />
                          </a>
                        {/if}
                      </div>
                    {/if}
                  {/if}

                  {if $children_count}
                    {for 0 to $fetch_limit as $index}
                      {set $child=$childrenNodesFinal[$index]}

                      {if $index|le($page_limit_navigator)}
                        {node_view_gui view=line content_node=$childrenNodesFinal[$index][1][1] current_node=$node index=$index|inc diggs=first_set( $slash_counts[$childrenNodesFinal[$index][1][1].contentobject_id], 0 )}
                      {/if}

                      {delimiter}
                      {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
                      {/delimiter}
                    {/for}
                  {else}
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                    <p>No stories in this category yet. <a href="/submit">Submit a story</a> to the "{$node.name|wash}" category.</p>
                    <div style="border-top: 1px solid var(--border-accent);"></div>
                  {/if}
                {/if}

                {* Bottom Pagination - only for subcategories with stories *}
                {if and( ne($node.node_id, 687), ne($node.path_string, '/1/687/') )}
                {def $current_offset=first_set($view_parameters.offset, 0)
                     $page_count=ceil(div($children_count, $page_limit_navigator))
                     $current_page=div($current_offset, $page_limit_navigator)
                     $prev_offset=sub($current_offset, $page_limit_navigator)
                     $next_offset=sum($current_offset, $page_limit_navigator)
                     $dir_param=cond($view_parameters.dir, concat('/(dir)/', $view_parameters.dir), '')}
                
                {if $page_count|gt(1)}
                <div class="row">
                  <div class="paginate" id="fh-pag-div-bottom">
                    <div class="menu2" id="fh-paginate">
                      
                      {if $view_parameters.dir|eq(1)}
                        {* Reversed logic: Newer = higher offset (next) *}
                        {if $next_offset|lt($children_count)}
                          <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$next_offset,$dir_param)|ezurl}>&laquo; Newer</a>
                        {else}
                          <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">&laquo; Newer</a>
                        {/if}
                      {else}
                        {* Normal logic: Newer = lower offset (prev) *}
                        {if $current_offset|gt(0)}
                          {if $prev_offset|le(0)}
                            <a class="prevnextbutact" href={concat($node.url_alias,$dir_param)|ezurl}>&laquo; Newer</a>
                          {else}
                            <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$prev_offset,$dir_param)|ezurl}>&laquo; Newer</a>
                          {/if}
                        {else}
                          <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">&laquo; Newer</a>
                        {/if}
                      {/if}
                      
                      {for 0 to sub($page_count, 1) as $page_num}
                        {def $page_offset=mul($page_num, $page_limit_navigator)
                             $display_num=cond($view_parameters.dir|eq(1), sub($page_count, $page_num), $page_num|inc)}
                        {if $page_offset|eq($current_offset)}
                          <span class="active">{$display_num}</span>
                        {else}
                          {if $page_offset|eq(0)}
                            <span><a href={concat($node.url_alias,$dir_param)|ezurl}>{$display_num}</a></span>
                          {else}
                            <span><a href={concat($node.url_alias,'/(offset)/',$page_offset,$dir_param)|ezurl}>{$display_num}</a></span>
                          {/if}
                        {/if}
                        {undef $page_offset $display_num}
                      {/for}
                      
                      {if $view_parameters.dir|eq(1)}
                        {* Reversed logic: Older = lower offset (prev) *}
                        {if $current_offset|gt(0)}
                          {if $prev_offset|le(0)}
                            <a class="prevnextbutact" href={concat($node.url_alias,$dir_param)|ezurl}>Older &raquo;</a>
                          {else}
                            <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$prev_offset,$dir_param)|ezurl}>Older &raquo;</a>
                          {/if}
                        {else}
                          <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">Older &raquo;</a>
                        {/if}
                      {else}
                        {* Normal logic: Older = higher offset (next) *}
                        {if $next_offset|lt($children_count)}
                          <a class="prevnextbutact" href={concat($node.url_alias,'/(offset)/',$next_offset,$dir_param)|ezurl}>Older &raquo;</a>
                        {else}
                          <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">Older &raquo;</a>
                        {/if}
                      {/if}
                      
                      <span class="inactive more"></span>
                    </div>
                  </div>
                </div>
                {/if}
                {undef $current_offset $page_count $current_page $prev_offset $next_offset $dir_param}
                {/if}

        </div>{* End firehoselist *}
      </div>{* End firehose *}
    </div>{* End main-content *}
  </div>{* End main-wrap *}
</div>{* End container *}
{/cache-block}
