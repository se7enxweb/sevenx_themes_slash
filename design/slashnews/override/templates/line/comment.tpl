{* Comment - Line view - Slashdot style threaded comments *}
{def $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )
     $total_diggs=$total_count[0]
     $currentUserID=fetch( 'user', 'current_user' ).contentobject.id
     $current_node=false()
}
{default $indent=0}

<li class="comment full contain comment-item" id="comment-{$node.node_id}" data-comment-id="{$node.node_id}" data-depth="{$indent}" style="margin-left: {$indent}rem;">
  
  {* Comment wrapper - Slashdot .cw class *}
  <div class="cw">
    {* Comment header - Slashdot commentTop with title and details *}
    <div id="comment_top_{$node.node_id}" class="commentTop">
      <div class="title">
        <h4>
          <a href="#comment-{$node.node_id}" id="comment_link_{$node.node_id}" class="comment-anchor-link">{$node.name|wash}</a>
          <span id="comment_score_{$node.node_id}" class="score">
            (Score: {if $total_diggs|gt(0)}{$total_diggs}{else}0{/if})
          </span>
        </h4>
      </div>
      <div class="details">
 {* Voting controls in left column *}
  {attribute_view_gui
    attribute=$node.data_map.diggs
    node=$node
    total_count=$total_count
    total_diggs=$total_diggs
    current_node=$current_node
    currentUserID=$currentUserID}
      {def $user_submited=$node.data_map.author.content
             $user_submited_username=$user_submited
             $user_submited_node=$node.object.owner.main_node.url_alias}
        <span class="by">
          <span class="byby">by </span>
          {if $node.object.owner_id|eq( '10' )}
            <span class="comment-author">{if $user_submited_username|ne( '' )}{$user_submited_username}{else}Anonymous Coward{/if}</span>
          {else}
            <a class="comment-author" href={$user_submited_node|ezurl}>
              {if $user_submited_username|ne( '' )}{$user_submited_username}{else}Anonymous Coward{/if}
            </a>
          {/if}
          <span class="uid">
            <a href={$user_submited_node|ezurl}>({$node.object.owner_id})</a>
          </span>
        </span>
        <span class="otherdetails" id="comment_otherdetails_{$node.node_id}">
          on {$node.object.published|datetime( 'custom', '%l %F %d, %Y @%h:%i%a' )}
          (<a href="#comment-{$node.node_id}">#{$node.node_id}</a>)
        </span>
      </div>
    </div>
    
    {* Comment body - Slashdot commentBody *}
    <div class="commentBody">
      <div id="comment_body_{$node.node_id}">
        {$node.data_map.message.content|autolink|break}
      </div>
    </div>
    
    {* Comment controls - Slashdot commentSub *}
    <div class="commentSub" id="comment_sub_{$node.node_id}">
      {if fetch( 'content', 'access', hash( 'access', 'create',
                'contentobject', $node,
                'contentclass_id', 'comment' ) )}
      <a id="reply_link_{$node.node_id}" class="btn link" href={"content/action"|ezurl} onclick="toggleReplyForm({$node.node_id}); return false;">Reply to This</a>
      <form id="reply_form_{$node.node_id}" method="post" action={"content/action"|ezurl} style="display: none;">
        <input type="hidden" name="ClassIdentifier" value="comment">
        <input type="hidden" name="NodeID" value="{$node.object.main_node.node_id}">
        <input type="hidden" name="ContentLanguageCode" value="{ezini( 'RegionalSettings', 'Locale', 'site.ini')}">
        <input type="hidden" name="NewButton" value="Submit Reply">
      </form>
      {else}
      <a href={"/user/login"|ezurl} class="btn link">Log in to comment</a>
      {/if}
    </div>
  </div>
  {*<div class="attribute-byline float-break">
      <p class="date">{$node.object.published|l10n(datetime)}</p>
      <p class="author">{$node.data_map.author.content|wash}</p>
    </div>*}


  {def $childNodes = array()}
  {def $fetch_limit = 460
     $page_limit = 800
     $page_limit_navigator = 6
     $classes = array( 'comment' )
     $children = array()
     $childrenNodes = array()
     $children_count = 0
     $total_count=0
     $total_diggs=0
     $parent_node_id=$node.node_id
     $child=false()

}

  {set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
    'class_filter_type', 'include',
    'class_filter_array', $classes,
    'depth', 1,
    'sort_by', array( array( 'attribute' false(), 382 ),
    array( 'priority', false() ),
    array( 'published', true() ) ),
      'limit', $page_limit ) )
     $children_count=fetch( content, 'list_count', hash( 'parent_node_id', $parent_node_id,
    'depth', 1,
    'class_filter_type', 'include',
    'class_filter_array', $classes ) )}

  {def $total_index=$counter|sum($view_parameters.offset)|sum(1)
          $counter=1}

  {if $children_count}
    {foreach $children as $index => $child}
      {def $childrenNodeIndex=$index|sum(1)}
      {if is_object( $children[$childrenNodeIndex] )}
        {cache-block keys=$children[$childrenNodeIndex]}
        {if and( $total_index|ge(0), $counter|le($page_limit_navigator) )}
          {def $new_indent=$indent|inc()}
          {if $new_indent|le(10)}
            {node_view_gui view=line content_node=$children[$childrenNodeIndex] current_node=$node index=$total_index indent=$new_indent}
          {/if}
          {undef $new_indent}
        {/if}
        {/cache-block}

        {* {delimiter}
      {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
      {/delimiter} *}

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
      {/if}
    {/foreach}
  {else}
  {/if}
  {else}
  {if $children_count}
    {foreach $children as $index => $child}
      {cache-block keys=$child}
      {node_view_gui view=line content_node=$child current_node=$node index=$index indent=$child.depth|sub(6)}
      {/cache-block}
      {* {delimiter}
      {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
      {/delimiter} *}
    {/foreach}
  {/if}
  {/if}

  {undef $counter $children_count $children $total_index $indent}

</li>