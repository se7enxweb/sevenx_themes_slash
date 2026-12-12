{* The vote widget of a story or comment.
   It is the same for every reader, so the lists around it can be kept in cache-blocks: both forms of the widget are
   written, the vote-up form between <!--sdg:<object id>:up--> and <!--/sdg-->, the undigg form between
   <!--sdg:<object id>:dn--> and <!--/sdg-->. The pagelayout keeps the one that fits the reader
   ({$module_result.content|slash_vote_state}, sevenx_slash): one query for the whole page, never cached per member.
   Anonymous readers always get the vote-up form. *}
{def $display_node=cond(is_set($view_parameters.node), $view_parameters.node, $node)
     $display_current_node=cond(is_set($view_parameters.current_node), $view_parameters.current_node, cond(is_set($current_node), $current_node, $node))
     $vote_oid=$display_node.contentobject_id
     $comments_href=''
     $redirect_up='/'
     $redirect_dn='/'}
{if $display_current_node.parent_node_id|ne( 687 )}
  {set $comments_href=concat("/contextual/diggcollectedinfo/", $display_node.node_id, "/")|ezurl()}
{else}
  {set $comments_href=concat($display_node.url_alias, "/")|ezurl()}
{/if}
{if $display_current_node.node_id|ne( 707 )}
  {* the parent fetched once (each .parent asks the database again) *}
  {def $vote_parent=$display_node.parent}
  {if $vote_parent.parent_node_id|eq( 687 )}
    {set $redirect_up=$display_node.url_alias|ezurl('no')
         $redirect_dn=$vote_parent.url_alias|ezurl('no')}
  {/if}
  {undef $vote_parent}
{/if}
<form method="post" action={"contextual/action"|ezurl} name="digg{$display_node.node_id}" id="digg{$display_node.node_id}">
  <input type="hidden" name="ContentNodeID" value="{$display_node.node_id}">
  <input type="hidden" name="ContentObjectID" value="{$vote_oid}">
  <input type="hidden" name="ViewMode" value="full">
  <!--sdg:{$vote_oid}:up--><input type="hidden" name="collection_redirect" value="{$redirect_up}"><!--/sdg-->
  <!--sdg:{$vote_oid}:dn--><input type="hidden" name="collection_redirect" value="{$redirect_dn}"><!--/sdg-->

  <ul class="article-digg">
    <!--sdg:{$vote_oid}:up-->
      <li>
        <a onClick="document.getElementById('ActionCollectDiggInformation{$display_node.node_id}').click(); return false;"
          onKeyPress="{literal}if(event.keyCode===13||event.keyCode===32){/literal}document.getElementById('ActionCollectDiggInformation{$display_node.node_id}').click(); return false;{literal}}{/literal}"
          href="#" class="article-up" aria-label="Vote up">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" width="20" height="20" aria-hidden="true">
            <path d="M13 12V20H11V12H4L12 4L20 12H13Z"></path>
          </svg>
        </a>
      </li>
      <li>
        <a href={$comments_href} id="diggs-{$display_node.node_id}" class="article-icon circle" aria-label="View comments and discussions">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" width="20" height="20" aria-hidden="true">
          <path d="M12 21.2L6.95 5.64L20.18 15.26H3.82L17.05 5.64Z"></path>
        </svg>
      </a>
    </li>
    <!--/sdg-->
    <!--sdg:{$vote_oid}:dn-->
    <li>
      <a href={$comments_href} class="article-icon circle" aria-label="View comments and discussions">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" width="20" height="20" aria-hidden="true">
          <path d="M12 21.2L6.95 5.64L20.18 15.26H3.82L17.05 5.64Z"></path>
        </svg>
      </a>
    </li>
    <li>
      <a onClick="document.getElementsByName('ContentObjectAttribute_data_option_value_{$display_node.data_map.diggs.id}')[1].checked = true;document.getElementById('ActionCollectDiggInformation{$display_node.node_id}').click(); return false;"
        onKeyPress="{literal}if(event.keyCode===13||event.keyCode===32){document.getElementsByName('ContentObjectAttribute_data_option_value_{/literal}{$display_node.data_map.diggs.id}{literal}')[1].checked = true;document.getElementById('ActionCollectDiggInformation{/literal}{$display_node.node_id}{literal}').click(); return false;}{/literal}"
        href="https://{ezsys('hostname')}/notice" class="article-down" aria-label="Vote down">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" width="20" height="20" aria-hidden="true">
          <path d="M13 12H20L12 20L4 12H11V4H13V12Z"></path>
        </svg>
      </a>
    </li>
    <!--/sdg-->
  </ul>
  <div class="content-diggs" style="display:none">
    {let option_id=cond( is_set( $#collection_attributes[$attribute.id]), $#collection_attributes[$attribute.id].data_int, false() )}
    <fieldset class="block">
      <legend>{$attribute.content.name}</legend>
      {section show=$attribute.content.option_list}

        {section show=$attribute.content.option_list|count|lt( 6 )}

          {section var=Options loop=$attribute.content.option_list}
            <label>
              <input type="radio" name="ContentObjectAttribute_data_option_value_{$attribute.id}" value="{$Options.item.id}"
                {if $Options.item.id|eq( $option_id )}checked="checked" {/if}>
              {$Options.item.value|wash()}
            </label>
          {/section}

          {section-else}
            <select name="ContentObjectAttribute_data_option_value_{$attribute.id}">
              {section var=Options loop=$attribute.content.option_list}
                <option value="{$Options.item.id}" {if $Options.item.id|eq( $option_id )}selected="selected" {/if}>
                  {$Options.item.value|wash()}</option>
              {/section}
            </select>
          {/section}

          {section-else}
            {'There are no options.'|i18n( 'design/standard/content/datatype' )}
          {/section}
          {/let}
        </fieldset>

        {if is_unset( $versionview_mode )}
          <input class="button" type="submit" id="ActionCollectDiggInformation{$display_node.node_id}"
            name="ActionCollectDiggInformation" value="{"Digg it"|i18n("design/ezwebin/full/poll")}">
          <input class="button" type="submit" name="ActionCollectDiggInformation"
            value="{"UnDigg it"|i18n("design/ezwebin/full/poll")}">
        {/if}

      </div>
    </form>
{undef $display_node $display_current_node $vote_oid $comments_href $redirect_up $redirect_dn}
