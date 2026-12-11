{* Get node and currentUserID from view_parameters if passed, otherwise use global context *}
{def $display_node=cond(is_set($view_parameters.node), $view_parameters.node, $node)
     $display_current_node=cond(is_set($view_parameters.current_node), $view_parameters.current_node, cond(is_set($current_node), $current_node, $node))
     $display_currentUserID=cond(is_set($view_parameters.currentUserID), $view_parameters.currentUserID, cond(is_set($currentUserID), $currentUserID, fetch('user', 'current_user').contentobject.id))
     $display_total_diggs=cond(is_set($view_parameters.total_diggs), $view_parameters.total_diggs, cond(is_set($total_diggs), $total_diggs, fetch('contextual', 'collected_digg_info_count_list', hash('object_attribute_id', $attribute.id))[0]))
     $userDuggStory=dugg($display_node.object.id, $display_currentUserID)|not}
<form method="post" action={"contextual/action"|ezurl} name="digg{$display_node.node_id}" id="digg{$display_node.node_id}">
  <input type="hidden" name="ContentNodeID" value="{$display_node.node_id}">
  <input type="hidden" name="ContentObjectID" value="{$display_node.object.id}">
  <input type="hidden" name="ViewMode" value="full">
  <input type="hidden" name="collection_redirect"
    value="{if $display_current_node.node_id|eq( 707 )}/{else}{if $display_node.parent.parent.node_id|eq( 687 )}{if $userDuggStory}{$display_node.url_alias|ezurl('no')}{else}{$display_node.parent.url_alias|ezurl('no')}{/if}{else}/{/if}{/if}">

  <ul class="article-digg">
    {if or( $display_currentUserID|eq( 10 ), $userDuggStory )}
      <li>
        <a onClick="{if or( $display_currentUserID|eq( 10 ), $userDuggStory )}document.getElementById('ActionCollectDiggInformation{$display_node.node_id}').click(); return false;{/if}"
          onKeyPress="{literal}if(event.keyCode===13||event.keyCode===32){/literal}{if or( $display_currentUserID|eq( 10 ), $userDuggStory )}document.getElementById('ActionCollectDiggInformation{$display_node.node_id}').click(); return false;{/if}{literal}}{/literal}"
          href="#" class="article-up" aria-label="Vote up">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" width="20" height="20" aria-hidden="true">
            <path d="M13 12V20H11V12H4L12 4L20 12H13Z"></path>
          </svg>
        </a>
      </li>
      <li>
        <a href={if $display_current_node.parent.node_id|ne( 687 )}
          {concat("/contextual/diggcollectedinfo/", $display_node.node_id, "/")|ezurl()} {else}
          {concat($display_node.url_alias, "/")|ezurl()} {/if} id="diggs-{$display_node.node_id}" class="article-icon circle" aria-label="View comments and discussions">
        &#9959;
      </a>
      {* <span class="digg-count">{if $display_total_diggs|ne('')}{$display_total_diggs}{else}0{/if}</span> *}
    </li>
    {else}
    <li>
      <a href={if $display_current_node.parent.node_id|ne( 687 )}
        {concat("/contextual/diggcollectedinfo/", $display_node.node_id, "/")|ezurl()} {else}
        {concat($display_node.url_alias, "/")|ezurl()} {/if} class="article-icon circle" aria-label="View comments and discussions">
        &#9959;
      </a>
      {* <span class="digg-count">{if $display_total_diggs|ne('')}{$display_total_diggs}{else}0{/if}</span> *}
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
    {/if}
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
{undef $display_node $display_current_node $display_currentUserID $display_total_diggs $userDuggStory}