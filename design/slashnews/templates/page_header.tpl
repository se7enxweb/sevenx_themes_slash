<!-- Header area: START -->
{* The part of the header that is the same for every member with the same roles (kept in the pagelayout's
   cache-block); the member's own links follow in parts/user_access.tpl, uncached, then page_header_end.tpl. *}

<div id="top_parent"></div>
<span id="topothepage"></span>
<h1 class="sr-only">SlashNews - Technology News and Discussion</h1>

		<div class="container">
			<div class="nav-wrap">
				<nav class="nav-primary" aria-label="Global Navigation">
					<div class="logo">
	<a href={"/"|ezurl} aria-label="SlashNews home"><span>./SlashNews</span></a>
</div>

{* Calculate Recent link with last page offset *}
{* a count, not a fetch of every story *}
{def $recent_count=fetch('content', 'tree_count', hash('parent_node_id', 687,
	                                                    'depth', 3,
	                                                    'class_filter_type', 'include',
	                                                    'class_filter_array',  array( 'story', 'youtube_video', 'instagram_video' ) ) )
	 $page_size=15
	 $last_page_offset=cond(gt($recent_count, 0), mul(floor(div(sub($recent_count, 1), $page_size)), $page_size), 0)
	 $recent_url=concat('all/(dir)/1/(offset)/', $last_page_offset)}
<ul class="nav-site">
	<li><a href={$recent_url|ezurl}><i class="icon-book"></i><span>Recent</span></a></li>
	<li class="firehose-menu">
		<ul class="filter-firehose">
			<li class="nav-label">Firehose <i class="icon-angle-right"></i></li>
			<li><a href={$recent_url|ezurl}>All</a></li>
			<li><a href={"/stories"|ezurl}>Popular</a></li>
		</ul>
		{undef $recent_count $page_size $last_page_offset $recent_url}
	</li>
	<li><a href={"/past"|ezurl} aria-label="Past stories archive"><i class="icon-chart-bar"></i><span>Past</span></a></li>
	<li><a href={"/ask"|ezurl}><i class="icon-comment"></i><span>Ask</span></a></li>
	<li><a href={"/c"|ezurl}><i class="icon-folder"></i> <span>Categories</span></a></li>
</ul>
{* Determine if we're in a valid category context for submission *}
{def $categories_node_id = 687
     $images_node = fetch('content', 'node', hash('node_id', fetch('content', 'node', hash('node_path', '/c/images')).node_id))
     $images_node_id = cond(is_set($images_node.node_id), $images_node.node_id, 0)
     $is_in_category = and(is_set($current_node.path_array), 
                           $current_node.path_array|contains($categories_node_id),
                           ne($current_node.node_id, $categories_node_id))
     $can_submit_here = and($is_in_category, $current_user.is_logged_in)
     $submit_class = cond(eq($current_node.node_id, $images_node_id), 'image', 'story')}

{if $can_submit_here}
	{* User is logged in AND in a valid category subcategory - show submit form *}
	<form method="post" action={"content/action"|ezurl} style="display: inline;">
		<input type="hidden" name="ClassIdentifier" value="{$submit_class}">
		<input type="hidden" name="NodeID" value="{$current_node.node_id}">
		<input type="hidden" name="ContentLanguageCode" value="{ezini('RegionalSettings', 'Locale', 'site.ini')}">
		<button type="submit" name="NewButton" class="btn btn-success">Submit</button>
	</form>
{elseif $current_user.is_logged_in}
	{* User is logged in but NOT in a valid category - link to categories page *}
	<a href={" /c"|ezurl} class="btn btn-success" aria-label="Submit a story - select a category first">Submit</a>
{* User not logged in: Submit removed to avoid redundancy with Login link below *}
{/if}
{undef $categories_node_id $images_node $images_node_id $is_in_category $can_submit_here $submit_class}
				</nav>
				<nav class="nav-user" aria-label="user access and account controls">
					<div id="main-top-nav-wrapper">
<form id="search" class="form-inline nav-search-form" method="get" action={"/content/search"|ezurl}>
	<div class="form-group">
		<label class="sr-only" for="sitesearch">Search SlashNews</label>
		<div class="input-group">
            <input type="hidden" name="SubTreeArray" value="710">
			<input type="text" id="sitesearch" name="SearchText" value="" placeholder="Search" aria-label="Search SlashNews">
		</div>
	</div>
	<button type="submit" class="btn icon-search" aria-label="Search"><span class="sr-only">Search</span></button>
</form>
