{* Story - Line view
   The line is kept in two cache-blocks per story and page (everything but the "hours ago"), keyed on what changes it:
   the story (object modified), its comments (modified_subnode) and its vote count. ignore_content_expiry: publishing
   elsewhere does not throw them away; a rename of the category or the member shows after at most an hour.
   Lists pass the vote count in as diggs= (one query for the whole list, slash_digg_counts); else it is fetched here.
   The vote widget is the same for every reader (see content/datatype/collect/ezdiggboxoption.tpl). *}
{if is_set( $diggs )}
  {def $total_diggs=$diggs}
{else}
  {def $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $node.data_map.diggs.id ) )
       $total_diggs=$total_count[0]}
{/if}
{def $line_key=array( 'slash-line-story', $node.node_id, $node.object.modified, $node.modified_subnode, $total_diggs|int, first_set( $current_node.node_id, 0 ) )
     $now=currentdate()
     $diff_seconds=sub( $now, $node.object.published )
     $hours_ago=round( div( $diff_seconds, 3600 ) )
     $days_ago=round( div( $diff_seconds, 86400 ) )}
{cache-block keys=$line_key|append( 'a' ) ignore_content_expiry cache_ttl=3600}
{* the category, fetched once: every $node.parent asks the database again *}
{def $story_parent=$node.parent}
{def $user_submited=$node.object.author_array.0
     $user_submited_username=$user_submited.login
     $user_submited_node=$user_submited.contentobject.main_node.url_alias
     $source_domain=$node.data_map.link.content|explode('//').1|explode('/').0
}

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
							<img src="{$cat_img_alias.url|ezroot(no)}" width="{$cat_img_alias.width}" height="{$cat_img_alias.height}" alt="{$story_parent.name|wash}" title="{$story_parent.name|wash}" loading="lazy" decoding="async">
							{set $cat_img_shown = true()}
							{undef $cat_img_alias}
						{/if}
						{undef $cat_img_obj}
					{/if}
					{undef $cat_img_relations}
				{/if}
				{* Fallback to default image if no category image found *}
				{if not($cat_img_shown)}
					<img src={"category-default.svg"|ezimage} width="64" height="64" alt="{$story_parent.name|wash}" title="{$story_parent.name|wash}" loading="lazy" decoding="async">
				{/if}
				{undef $cat_img_shown}
			</a>
		</span>
	    
		<h2 class="story">
			<span id="title-{$node.contentobject_id}" class="story-title">
			<a href={$node.url_alias|ezurl}>{$node.data_map.title.content|wash}</a>
				{if $node.data_map.link.has_content}
					<span class="no extlnk">
					<a class="story-sourcelnk" href={$node.data_map.link.content|ezurl} title="External link - {$node.data_map.link.content|wash}" target="_blank" rel="noopener noreferrer"> ({$source_domain}) </a>
					</span>
				{/if}
			</span>
			{if $node.children_count|gt(0)}
				<span class="comment-bubble">
					<a href={concat($node.url_alias, '#comments')|ezurl} aria-label="{$node.children_count} comments">{$node.children_count}</a>
				</span>
			{/if}
		</h2>
		<div class="details" id="details-{$node.contentobject_id}">
			<div class="story-details">
				<div class="story-byline">
					<span class="story-views">
					<span class="sodify" onclick="{literal}firehose_set_options('color', 'red'){/literal}" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32)firehose_set_options('color', 'red'){/literal}" tabindex="0" role="button" title="Filter Firehose to entries rated red or better"></span>
					<a href={concat('/#topic-', $node.contentobject_id )}><span class="icon-beaker pop1" title="Filter Firehose to entries rated red or better" onclick="{literal}firehose_set_options('color', 'red'){/literal}" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32)firehose_set_options('color', 'red'){/literal}" tabindex="0" role="button"><span></a></span></span>
					</span>
					<div class="voting-section">{attribute_view_gui attribute=$node.data_map.diggs view_parameters=hash('node', $node, 'current_node', $node, 'total_diggs', $total_diggs)}</div><span class="vote-count">{if $total_diggs|ne('')}{$total_diggs}{else}0{/if}</span> Posted by 
					{if $user_submited_username}
						<a href={$user_submited_node|ezurl} rel="nofollow">{$user_submited_username}</a>
					{else}
						Anonymous
					{/if}
{undef $user_submited $user_submited_username $user_submited_node $source_domain}
{/cache-block}
					<time id="fhtime-{$node.contentobject_id}" datetime="{$node.object.published|datetime( 'custom', '%Y-%m-%d %H:%i:%s' )}">
						{if $hours_ago|lt(24)}
							{$hours_ago} hours ago
						{else}
							{$days_ago} days ago
						{/if}
					</time>
{cache-block keys=$line_key|append( 'b' ) ignore_content_expiry cache_ttl=3600}
{if is_unset( $story_parent )}{def $story_parent=$node.parent}{/if}
					{if $node.data_map.department_slug.has_content}
						from the <span class="dept-text">{$node.data_map.department_slug.content|explode(' ')|implode('-')|wash}</span> dept.
					{elseif $story_parent.name}
						from the <span class="dept-text">{$story_parent.name|wash}</span> dept.
					{/if}

					{if $node.data_map.theme_song.has_content}
						<span class="theme-song">Post theme song: <a href={$node.data_map.theme_song.content|ezurl} target="_blank" rel="noopener noreferrer">{$node.data_map.theme_song.data_text|wash}</a></span>
					{/if}
				</div>
		</div>
	</div>
</header>

<div class="body" id="fhbody-{$node.contentobject_id}">
		{if $node.data_map.intro.has_content}
			<div id="text-{$node.contentobject_id}" class="p">
				{attribute_view_gui attribute=$node.data_map.intro}
			</div>
		{/if}
		
		{* Prevent duplicate display: only show body if it differs from intro *}
		{if $node.data_map.body.has_content}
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
				<div id="text-body-{$node.contentobject_id}" class="p">
					{attribute_view_gui attribute=$node.data_map.body}
				</div>
			{/if}
			
			{undef $intro_text $body_text}
		{/if}
	</div>
</article>
{undef $story_parent}
{/cache-block}
{undef $line_key $now $diff_seconds $hours_ago $days_ago}
