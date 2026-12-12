{* Comment - Line view - Slashdot style threaded comments *}
{* The comment class has no diggs attribute on every installation: the score and the vote buttons only where it has *}
{def $has_diggs=is_set( $node.data_map.diggs )
     $total_count=array( 0 )
     $currentUserID=fetch( 'user', 'current_user' ).contentobject.id
     $current_node=false()
     $depth=first_set( $indent, 0 )
}
{if $has_diggs}
  {set $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )}
{/if}
{def $total_diggs=$total_count[0]}

<li class="comment full contain comment-item" id="comment-{$node.node_id}" data-comment-id="{$node.node_id}" data-depth="{$depth}" style="margin-left: {$depth}rem;">
  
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
  {if $has_diggs}
  {attribute_view_gui
    attribute=$node.data_map.diggs
    node=$node
    total_count=$total_count
    total_diggs=$total_diggs
    current_node=$current_node
    currentUserID=$currentUserID}
  {/if}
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


  {* Replies: each one once, ten levels deep at most *}
  {def $children=fetch( 'content', 'list', hash( 'parent_node_id', $node.node_id,
                                                 'class_filter_type', 'include',
                                                 'class_filter_array', array( 'comment' ),
                                                 'depth', 1,
                                                 'sort_by', array( array( 'priority', false() ), array( 'published', true() ) ),
                                                 'limit', 800 ) )
       $new_depth=$depth|inc()}
  {if and( $children|count, $new_depth|le( 10 ) )}
    {foreach $children as $index => $child}
      {node_view_gui view=line content_node=$child current_node=$node index=$index indent=$new_depth}
    {/foreach}
  {/if}
  {undef $children $new_depth}

</li>
{undef $has_diggs $total_count $total_diggs $currentUserID $current_node $depth}
