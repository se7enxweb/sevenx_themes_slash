<!-- Header area: START -->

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
{def $all_node=fetch('content', 'node', hash('node_id', 687))
	 $recent_stories=fetch('content', 'tree', hash('parent_node_id', $all_node.node_id,
	                                               'depth', 3,
												   'class_filter_type', 'include',
												   'class_filter_array',  array( 'story', 'youtube_video', 'instagram_video' ) ) )
     $recent_count=count($recent_stories)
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
		{undef $all_node $recent_stories $recent_count $page_size $last_page_offset $recent_url}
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
<ul class="user-access">
{def $cu_main_id=$current_user.contentobject.main_node_id
     $cu_main_node=fetch(content, node, hash( node_id, $cu_main_id) )
     $cu_main_node_uri=$cu_main_node.url_alias
     $cu_diggs_uri=concat( $cu_main_node.url_alias, '/diggs')
     $cu_submitted_uri=concat( $cu_main_node.url_alias, '/submitted')}
                        {if $current_user.contentobject_id|ne(10)}
                            <li>
                                <form name="edit-user-profile" method="post" action={'/content/action'|ezurl}>
                                    <input type="hidden" name="ContentNodeID" value="{$current_user.contentobject.main_node.node_id}" />
                                    <input type="hidden" name="ContentObjectID" value="{$current_user.contentobject.id}" />
                                    <input type="hidden" name="NodeID" value="{$current_user.contentobject.main_node.node_id}" />
                                    <input name="ContentObjectLanguageCode" value="eng-US" type="hidden">
                                    <input type="submit" name="EditButton" value="Submit" id="btn-edit-user-profile-submit" style="display: none;" />
                                    <a href="#" role="submit" class="dropdown-link"
                                     {if $pagedata.is_edit} onclick="return false;" {else}onclick="event.preventDefault();document.getElementById('btn-edit-user-profile-submit').click();"{/if}>edit</a>
                                </form>
                            </li>
                            <li><a href={$cu_main_node_uri|ezurl}>profile</a></li>
                        {/if}
	{if $current_user.is_logged_in}
		<li>
			<a href={concat("/user/edit/", $current_user.contentobject_id)|ezurl}><i class="icon-user"></i><span>account</span></a>
		</li>
		<li>
			<a href={"/user/logout"|ezurl}><i class="icon-logout"></i><span> Logout</span></a>
		</li>
	{else}
		<li>
			<a href={"/user/login"|ezurl} onclick="{literal}show_login_box(); return false;{/literal}" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32){show_login_box(); return false;}{/literal}"><i class="icon-login"></i><span> Login</span></a>
		</li>
		<li class="nav-label">or</li>
		<li>
			<a href={"/user/register"|ezurl}><i class="icon-user-add"></i><span> Sign up</span></a>
		</li>
	{/if}
	{* Dark Mode Toggle Button *}
	<li>
		<button class="dark-mode-btn" type="button" aria-label="Toggle dark mode" aria-pressed="false">
			<svg class="icon-moon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" width="18" height="18">
				<path d="M10 7C10 10.866 13.134 14 17 14C18.9584 14 20.729 13.1957 21.9995 11.8995C22 11.933 22 11.9665 22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C12.0335 2 12.067 2 12.1005 2.00049C10.8043 3.27098 10 5.04157 10 7ZM4 12C4 16.4183 7.58172 20 12 20C15.0583 20 17.7158 18.2839 19.062 15.7621C18.3945 15.9187 17.7035 16 17 16C12.0294 16 8 11.9706 8 7C8 6.29648 8.08133 5.60547 8.2379 4.938C5.71611 6.28423 4 8.9417 4 12Z"></path>
			</svg>
			<svg class="icon-sun" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" width="18" height="18">
				<path d="M12 18C8.68629 18 6 15.3137 6 12C6 8.68629 8.68629 6 12 6C15.3137 6 18 8.68629 18 12C18 15.3137 15.3137 18 12 18ZM12 16C14.2091 16 16 14.2091 16 12C16 9.79086 14.2091 8 12 8C9.79086 8 8 9.79086 8 12C8 14.2091 9.79086 16 12 16ZM11 1H13V4H11V1ZM11 20H13V23H11V20ZM3.51472 4.92893L4.92893 3.51472L7.05025 5.63604L5.63604 7.05025L3.51472 4.92893ZM16.9497 18.364L18.364 16.9497L20.4853 19.0711L19.0711 20.4853L16.9497 18.364ZM19.0711 3.51472L20.4853 4.92893L18.364 7.05025L16.9497 5.63604L19.0711 3.51472ZM5.63604 16.9497L7.05025 18.364L4.92893 20.4853L3.51472 19.0711L5.63604 16.9497ZM23 11V13H20V11H23ZM4 11V13H1V11H4Z"></path>
			</svg>
		</button>
    </li>	
	</ul>
	</div>
	</nav>
</div>
<div class="nav-secondary-wrap">
	<nav class="nav-secondary" aria-label="Secondary navigation">
	<ul>
		<li class="nav-label">Topics: </li>
		<li><a href={"/c/news"|ezurl}>News</a></li>
		<li><a href={"/c/technology"|ezurl}>Technology</a></li>
		<li><a href={"/c/software"|ezurl}>Software</a></li>
		<li><a href={"/c/exponential"|ezurl}>Exponential</a></li>
		<li><a href={"/c/worldnews"|ezurl}>World News</a></li>
		<li><a href={"/c"|ezurl}>more categories</a></li>
	</ul>
</nav>
<nav class="nav-social" aria-label="Social navigation">
	<ul>
		<li class="nav-label">Follow us:</li>
		<li><a href={ezini( 'SlashThemeSettings', 'MainFeedURL', 'slash.ini' )|ezurl} target="_blank" rel="nofollow" title="Follow our RSS Feed"><i class="icon-rss-squared"></i><span class="sr-only">RSS</span></a></li>
	</ul>
</nav>

</div>
</div>

<!-- Header area: END -->