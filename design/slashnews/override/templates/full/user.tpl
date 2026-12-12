{* User - Full view *}
{* the same page for every anonymous reader: kept 5 minutes; signed-in readers get their own header links and
   vote buttons (pagelayout), so their pages are never kept in a copy shared by a role *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}0{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}
{def $childNodes = array()}

<div class="border-box">
  <div class="border-tl">
    <div class="border-tr">
      <div class="border-tc"></div>
    </div>
  </div>
  <div class="border-ml">
    <div class="border-mr">
      <div class="border-mc float-break">

        <div class="content-view-full">
          <div class="class-folder">
          </div>

          <h2 class="section-title">Profile</h2>
          <div class="card">
            <div class="card-body">
              <div class="card-header">
                <h3 class="card-title">User information</h3>
                {def $rssfeedlist = fetch( 'rssfeeds', 'subtree_list', hash( 'node_id', $node.node_id, 'max_depth', 1 ) )
                    $rssfeed = $rssfeedlist.0
                    $has_rssfeed = is_object( $rssfeed )}

                {if $has_rssfeed}
                  {def $rssfeed_uri = $rssfeed.access_url
                    $rssfeed_alt_text = concat( "ATOM Feed. ", $node.name,"'s"," user submited stories via user driven ATOM Feed. Subscribe to this rss feed for notifications of new content from this user.")
                    $rssfeed_url = concat( '/rss/feed/', $rssfeed_uri )}
                  <a href={$rssfeed_url|ezurl} title="{$rssfeed_alt_text}" class="rss-icon">
                    <img id="rssIconImage" src={"logos/brands/rss_feed_page_icon.png"|ezimage} alt="{$rssfeed_alt_text}"
                      title="{$rssfeed_alt_text}" />
                  </a>
                {/if}
              </div>

              <table class="table table-bordered slash-profile">
                <tbody>
                  <tr>
                    <th>Name</th>
                    <td>{$node.data_map.first_name.content|wash} {$node.data_map.last_name.content|wash}</td>
                  </tr>
                  <tr>
                    <th>Username</th>
                    <td>{$node.data_map.user_account.content.login}</td>
                  </tr>
                  <tr>
                    <th>Joined at</th>
                    <td>
                      {$node.data_map.user_account.content.contentobject.published|datetime( 'custom', '%Y/%m/%d @ %h:%i %a' )}</td>
                  </tr>
                  {*                  <tr>
                        <th>Email</th>
                        <td></td>
                      </tr>
                      *}
                  <tr>
                    <th>About</th>
                    <td>{if $node.object.data_map.signature.has_content}
                        <div class="attribute-short">
                          {attribute_view_gui attribute=$node.data_map.signature}
                      </div>{/if}
                    </td>
                  </tr>
                  {if $node.object.data_map.image.has_content}
                    <tr>
                      <th>Image</th>
                      <td>
                        <div class="attribute-profile-image">
                          {attribute_view_gui attribute=$node.data_map.image image_class="large"}
                        </div>
                      </td>
                    </tr>
                  {/if}
                  {* The member's submitted and upvoted stories. Members who joined before slash have a category
                     (submitted) and a folder (upvoted) below their profile; every other member gets the same lists on
                     the profile itself, chosen by the view parameter (stories): /(stories)/submitted, /(stories)/upvoted.
                     Both lists are fetched by the member (owner, votes), not by the nodes below the profile. *}
                  {def $member_stories = first_set( $view_parameters.stories, 'submitted' )
                       $member_submitted_uri = concat( $node.url_alias, '/(stories)/submitted' )
                       $member_diggs_uri = concat( $node.url_alias, '/(stories)/upvoted' )}
                  {foreach $node.children as $member_child}
                      {if eq( $member_child.class_identifier, 'folder' )}
                          {set $member_diggs_uri = $member_child.url_alias}
                      {elseif eq( $member_child.class_identifier, 'category' )}
                          {set $member_submitted_uri = $member_child.url_alias}
                      {/if}
                  {/foreach}
                  <tr>
                    <th>Links</th>
                    <td>
                      <a href={$member_submitted_uri|ezurl} class="link">submissions</a> |
                      <a href={$member_diggs_uri|ezurl} class="link">upvoted</a>
                      {* | <a href={concat( $node.url_alias,'/comments')|ezurl}} class="link">comments</a> *}
                      {* | <a href="#" class="link">favourites</a> *}
                    </td>
                  </tr>

                  <tr>
                    <th>
                      {if eq( $member_stories, 'upvoted' )}
                        <a class="link" href={$member_diggs_uri|ezurl()}>Upvoted Stories</a>
                      {else}
                        <a class="link" href={$member_submitted_uri|ezurl()}>Submitted Stories</a>
                      {/if}
                    </th>
                    <td>
                      {include uri='design:parts/member_stories.tpl'
                               mode=cond( eq( $member_stories, 'upvoted' ), 'dugg', 'submitted' )
                               member_id=$node.contentobject_id
                               limit=10
                               offset=first_set( $view_parameters.offset, 0 )
                               page_uri=concat( $node.url_alias, '/(stories)/', cond( eq( $member_stories, 'upvoted' ), 'upvoted', 'submitted' ) )
                               more_uri=false()
                               current_node=$node}
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

        </div>
      </div>
    </div>
    <div class="border-bl">
      <div class="border-br">
        <div class="border-bc"></div>
      </div>
    </div>
</div>