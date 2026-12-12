{* Story - Full view *}

{*def    $image_variation=ezini( 'LightboxSettings' , 'FullImageSize' , 'lightbox.ini' )*}
{* the same page for every anonymous reader: kept 5 minutes; signed-in readers get their own header links and
   vote buttons (pagelayout), so their pages are never kept in a copy shared by a role *}
{if fetch( 'user', 'current_user' ).is_logged_in}{set-block scope=root variable=cache_ttl}0{/set-block}{else}{set-block scope=root variable=cache_ttl}300{/set-block}{/if}
{* Kept in two cache-blocks per story and set of roles (everything but the "hours ago"), never per member: the
   vote buttons are fitted to the reader by the pagelayout (slash_vote_state). Renewed by new content, by any vote
   (story and comment counts) and after an hour. *}
{def $now=currentdate()
     $diff_seconds=sub( $now, $node.object.published )
     $hours_ago=round( div( $diff_seconds, 3600 ) )
     $days_ago=round( div( $diff_seconds, 86400 ) )
     $story_key=array( 'slash-story', $node.node_id, $node.object.modified, $node.modified_subnode, fetch( 'contextual', 'vote_version' ),
                       fetch( 'user', 'current_user' ).is_logged_in, fetch( 'user', 'current_user' ).role_id_list|implode( ',' ),
                       fetch( 'user', 'current_user' ).limited_assignment_value_list|implode( ',' ) )}
{cache-block keys=$story_key|append( 'a' ) cache_ttl=3600}
{def $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )
     $total_diggs=$total_count[0]
     $user_submited=$node.object.author_array.0
     $user_submited_username=$user_submited.login
     $user_submited_node=$user_submited.contentobject.main_node.url_alias
     $source_domain=$node.data_map.link.content|explode('//').1|explode('/').0
     $story_parent=$node.parent}

{* include uri='design:parts/page_nav_sidebar.tpl' current_node=$node *}


<!-- Article -->
<div id="firehose" class="nothumbs">
<article id="firehose-{$node.contentobject_id}" data-fhid="{$node.contentobject_id}" data-fhtype="story" class="fhitem fhitem-story article usermode thumbs grid_24">
	<span class="sd-info-block" style="display: none">
		<span class="sd-key-firehose-id">{$node.contentobject_id}</span>
		<span class="type">story</span>
	</span>

	<header>
		<span class="topic" id="topic-{$node.contentobject_id}">
			<a href={concat($story_parent.url_alias)|ezurl} title="{$story_parent.name|wash}">
				{* Display category image from object relation *}
				{def $cat_img_shown = false()}
				{if and($story_parent.data_map.category_image.has_content, $story_parent.data_map.category_image.content.relation_list)}
					{def $cat_img_relations = $story_parent.data_map.category_image.content.relation_list}
					{if $cat_img_relations|count|gt(0)}
						{def $cat_img_obj = fetch('content', 'object', hash('object_id', $cat_img_relations.0.contentobject_id))}
						{if and($cat_img_obj, $cat_img_obj.data_map.image.has_content)}
							{def $cat_img_alias = $cat_img_obj.data_map.image.content.medium}
							<img src="{$cat_img_alias.url|ezroot(no)}" width="{$cat_img_alias.width}" height="{$cat_img_alias.height}" alt="{$story_parent.name|wash}" title="{$story_parent.name|wash}">
							{set $cat_img_shown = true()}
							{undef $cat_img_alias}
						{/if}
						{undef $cat_img_obj}
					{/if}
					{undef $cat_img_relations}
				{/if}
				{* Fallback to default image if no category image found *}
				{if not($cat_img_shown)}
					<img src={"category-default.svg"|ezimage} width="64" height="64" alt="{$story_parent.name|wash}" title="{$story_parent.name|wash}">
				{/if}
				{undef $cat_img_shown}
			</a>
		</span>
			</a>
		</span>
	    
		<h2 class="story">
			<span id="title-{$node.contentobject_id}" class="story-title">
			{if $node.data_map.link.has_content}
				<a href={$node.data_map.link.content|ezurl} target="_blank" rel="noopener noreferrer">{$node.data_map.title.content|wash}</a>
			{else}
				<a href={$node.url_alias|ezurl}>{$node.data_map.title.content|wash}</a>
			{/if}
				{if $node.data_map.link.has_content}
					<span class="no extlnk">
						<a class="story-sourcelnk" href={$node.data_map.link.content|ezurl} title="External link - {$node.data_map.link.content|wash}" target="_blank" rel="noopener noreferrer"> ({$source_domain}) </a>
					</span>
				{/if}
			</span>
			{if $node.children_count|gt(0)}
				<span class="comment-bubble">
					<a href={concat($node.url_alias, '#comments')|ezurl} title="">{$node.children_count}</a>
				</span>
			{/if}
		</h2>
		<div class="details" id="details-{$node.contentobject_id}">
			<div class="story-details">
				<div class="story-byline">
				<span class="story-views">
					<span class="sodify" title="Filter Firehose to entries rated red or better"></span>
					<span class="icon-beaker pop1" title="Filter Firehose to entries rated red or better"><span></span></span>
				</span>
                <div class="voting-section">{attribute_view_gui attribute=$node.data_map.diggs view_parameters=hash('node', $node, 'current_node', $node, 'total_diggs', $total_diggs)}</div><span class="vote-count">{$total_diggs}</span> Posted by 
					{if $user_submited_username}
						<a href={$user_submited_node|ezurl} rel="nofollow">{$user_submited_username}</a>
					{else}
						Anonymous
					{/if}
{undef $total_count $total_diggs $user_submited $user_submited_username $user_submited_node $source_domain}
{/cache-block}
					<time id="fhtime-{$node.contentobject_id}" datetime="{$node.object.published|datetime( 'custom', '%Y-%m-%d %H:%i:%s' )}">
						{if $hours_ago|lt(24)}
							{$hours_ago} hours ago
						{else}
							{$days_ago} days ago
						{/if}
					</time>
{cache-block keys=$story_key|append( 'b' ) cache_ttl=3600}
{if is_unset( $story_parent )}{def $story_parent=$node.parent}{/if}
					{if $node.data_map.department_slug.has_content}
						from the <span class="dept-text">{$node.data_map.department_slug.content|explode(' ')|implode('-')|wash}</span> dept.
					{elseif $story_parent.name}
						from the <span class="dept-text">{$story_parent.name|wash}</span> dept.
					{/if}				</div>
			</span>
		</div>
	</header>

	<div class="body" id="fhbody-{$node.contentobject_id}">
		{if $node.data_map.intro.has_content}
			<div id="text-{$node.contentobject_id}" class="p">
				{attribute_view_gui attribute=$node.data_map.intro}
			</div>
		{/if}
	</div>

	<aside class="novote">
	</aside>

	<footer class="clearfix meta article-foot">
		<div class="story-controls">
		</div>
		<div class="story-tags"></div>
	</footer>
</article>
</div>

{* Prevent duplicate display: only show body if it differs from intro *}
{if $node.data_map.body.content.is_empty|not}
    {def $intro_text=''
         $body_text=''}
    
    {* Extract text content from intro if it exists *}
    {if $node.data_map.intro.has_content}
        {if $node.data_map.intro.content.output.output_text}
            {set $intro_text=$node.data_map.intro.content.output.output_text|strip_tags|trim|wash}
        {else}
            {set $intro_text=$node.data_map.intro.content|strip_tags|trim|wash}
        {/if}
    {/if}
    
    {* Extract text content from body *}
    {if $node.data_map.body.content.output.output_text}
        {set $body_text=$node.data_map.body.content.output.output_text|strip_tags|trim|wash}
    {else}
        {set $body_text=$node.data_map.body.content|strip_tags|trim|wash}
    {/if}
    
    {* Only display body if it's different from intro *}
    {if ne($intro_text, $body_text)}
        <div class="attribute-long" style="margin-top: 1.5rem; padding: 1rem; border-radius: 4px; clear: both; float: none; width: 100%;">
            <h3 style="margin-bottom: 0.5rem;">Full Article:</h3>
            {attribute_view_gui attribute=$node.data_map.body}
        </div>
    {/if}
    
    {undef $intro_text $body_text}
{/if}

{if eq( ezini( 'article', 'ImageInFullView', 'content.ini' ), 'enabled' )}
    {if $node.data_map.image.has_content}
        <div class="attribute-image" style="margin-top: 1.5rem;">
            {def $image_node=fetch(content,node,hash( node_id, $node.object.data_map.image.content[relation_list].0.node_id ) )}
            {attribute_view_gui attribute=$node.data_map.image image_class=large href=$image_node.object.data_map.image.content[original].full_path|ezurl lightbox_class="large"}

            {if $node.data_map.caption.has_content}
                <div class="caption">
                    {attribute_view_gui attribute=$node.data_map.caption}
                </div>
            {/if}
        </div>
    {/if}
{/if}

<div class="news-details" style="margin-top: 1.5rem; padding: 1rem; border: 1px solid #ddd; border-radius: 4px; clear: both; width: 100%; float: none; display: block;">
    <h3 style="margin-bottom: 0.5rem; float: none; clear: both;"><a href="/about/faq/moderation" class="form-label" style="font-weight: bolder;" id="report">Moderation</a></h3>
    <div style="clear: both; float: none; width: 100%;">
    {attribute_view_gui attribute=$node.data_map.moderation slim=true()}
    </div>
    <form method="post" action={"contextual/action"|ezurl} name="diggs{$node.node_id}" id="diggs{$node.node_id}" style="margin-top: 1rem; clear: both; float: none;">
        <input type="hidden" name="ContentNodeID" value="{$node.node_id}">
        <input type="hidden" name="ContentObjectID" value="{$node.object.id}">
        <input type="hidden" name="ViewMode" value="full">
        <input type="hidden" name="collection_redirect" value="{$node.url_alias|ezurl('no')}">

        <input class="button" type="submit" style="display:none;" id="ActionCollectInformationModeration"
            name="ActionCollectInformation" value="{"Moderate Post"|i18n("design/ezwebin/full/poll")}" />
        <a class="btn btn-primary"
            onClick="document.getElementById('ActionCollectInformationModeration').click(); return false;"
            href="#">Moderate this story</a>
    </form>
</div>

{if is_unset( $versionview_mode )}
    {if $node.data_map.enable_comments.data_int}
        <div class="border-rounded" style="padding-top:1rem;padding-bottom:1rem;margin-top:1.5rem;margin-bottom:1rem;">
            
            {* Exact Slashdot comment header structure *}
            <section class="grid_24" id="d2header">
                <div>
                    <h2 class="commentspl test" id="comments">
                        <a href="{$node.url_alias|ezurl}">{$node.name|wash}</a>
                    </h2>
                    
                    <nav class="grid_24">
                        <div class="grid_14 widthauto">
                            <span class="ind"></span>
                            {if fetch( 'content', 'access', hash( 'access', 'create',
                                                'contentobject', $node,
                                                'contentclass_id', 'comment' ) )}
                            <form method="post" action={"content/action"|ezurl} style="display: inline;">
                                <input type="hidden" name="ClassIdentifier" value="comment">
                                <input type="hidden" name="NodeID" value="{$node.object.main_node.node_id}">
                                <input type="hidden" name="ContentLanguageCode" value="{ezini( 'RegionalSettings', 'Locale', 'site.ini')}">
                                <button type="submit" name="NewButton" value="Post" class="btn first">Post</button>
                            </form>
                            {else}
                            <a class="btn first" href={"/user/login"|ezurl}>Post</a>
                            {/if}
                            <a href="#" class="btn" id="d2loadall">Load All Comments</a>
                        </div>
                        <div class="grid_10 d1or2">
                            <div id="d2out" class="horizontal rooted grid_15">
                                <div id="d2act" class="rooted">
                                    <div class="loki" id="gods">
                                        <div id="bones" class="grid_12">
                                            <div class="ccw-count-container grid_24">
                                                <span id="ccw-full-count-text" class="grid_8 ccw-count-text tcenter">
                                                    <span id="ccw-full-count">{$node.children_count}</span><span id="ccw-full-phrase">&nbsp;Full</span>
                                                </span>
                                                <span id="ccw-abbr-count-text" class="grid_8 ccw-count-text">
                                                    <span id="ccw-abbr-count">0</span><span id="ccw-abbr-phrase">&nbsp;Abbreviated</span>
                                                </span>
                                                <span id="ccw-hidden-count-text" class="grid_8 ccw-count-text tright">
                                                    <span id="ccw-hidden-count">0</span><span id="ccw-hidden-phrase">&nbsp;Hidden</span>
                                                </span>
                                            </div>
                                            <div id="slider-container" style="margin-top: 5px; position: relative;">
                                                <input type="range" id="comment-threshold-slider" min="-1" max="5" value="0" step="1" style="width: 100%;">
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </nav>
                    
                    <section id="besttabs" class="grid_24">
                        <span class="legend">Comments Filter:</span>
                        <ul class="besttabslist">
                            <li class="active">
                                <a href="#" data-filter="all">All</a>
                            </li>
                            <li>
                                <a href="#" data-filter="insightful">Insightful</a>
                            </li>
                            <li>
                                <a href="#" data-filter="informative">Informative</a>
                            </li>
                            <li>
                                <a href="#" data-filter="interesting">Interesting</a>
                            </li>
                            <li>
                                <a href="#" data-filter="funny">Funny</a>
                            </li>
                        </ul>
                    </section>
                    
                    <aside class="grid_24">
                        <p>
                            <small><strong>The Fine Print:</strong> The following comments are owned by whoever posted them.  We are not responsible for them in any way.</small>
                        </p>
                    </aside>
                </div>
            </section>
            
            <div class="content-view-children">
                {foreach fetch_alias( comments, hash( parent_node_id, $node.node_id ) ) as $comment}
                    {node_view_gui view='line' content_node=$comment}
                {/foreach}
            </div>
            {if fetch( 'content', 'access', hash( 'access', 'create',
                                            'contentobject', $node,
                                            'contentclass_id', 'comment' ) )}
            <form method="post" action={"content/action"|ezurl}>
                <input type="hidden" name="ClassIdentifier" value="comment">
                <input type="hidden" name="NodeID" value="{$node.object.main_node.node_id}">
                <input type="hidden" name="ContentLanguageCode" value="{ezini( 'RegionalSettings', 'Locale', 'site.ini')}">
                <input class="btn btn-primary button new_comment" type="submit" name="NewButton"
                    value="{'New comment'|i18n( 'design/ezwebin/full/article' )}" />
            </form>
        {else}
            <p>{'%login_link_startLog in%login_link_end or %create_link_startcreate a user account%create_link_end to comment.'|i18n( 'design/ezwebin/full/article', , hash( '%login_link_start', concat( '<a href="', '/user/login'|ezurl(no), '">' ), '%login_link_end', '</a>', '%create_link_start', concat( '<a href="', "/user/register"|ezurl(no), '">' ), '%create_link_end', '</a>' ) )}
            </p>
        {/if}
    </div>
{/if}
{/if}
{undef $story_parent}
{/cache-block}
{undef $now $diff_seconds $hours_ago $days_ago $story_key}
