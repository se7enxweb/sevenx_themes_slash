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
<form id="search" class="form-inline nav-search-form" method="get" action={"https://search.slashnews.earth/content/search"|ezurl}>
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
			<a href={"https://login.slashnews.earth"|ezurl} onclick="{literal}show_login_box(); return false;{/literal}" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32){show_login_box(); return false;}{/literal}"><i class="icon-login"></i><span> Login</span></a>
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
		<li><a href="https://feed.slashnews.earth/" target="_blank" rel="nofollow" title="Follow our RSS Feed"><i class="icon-rss-squared"></i><span class="sr-only">RSS</span></a></li>
		<li><a href="https://www.instagram.com/slashnewsdotearth" target="_blank" rel="nofollow" title="Follow our Instagram"><i><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 448 512" style="height:23px;width:20px;margin: 3px 4px 0 4px;"><defs><linearGradient id="instagram-gradient" x1="0%" y1="100%" x2="100%" y2="0%"><stop offset="0%" style="stop-color:#FD5949;stop-opacity:1"></stop><stop offset="50%" style="stop-color:#D6249F;stop-opacity:1"></stop><stop offset="100%" style="stop-color:#285AEB;stop-opacity:1"></stop></linearGradient></defs><rect width="448" height="512" rx="15%" fill="url(#instagram-gradient)"></rect><path fill="#FFFFFF" d="M224.1 141c-63.6 0-114.9 51.3-114.9 114.9s51.3 114.9 114.9 114.9S339 319.5 339 255.9 287.7 141 224.1 141zm0 189.6c-41.1 0-74.7-33.5-74.7-74.7s33.5-74.7 74.7-74.7 74.7 33.5 74.7 74.7-33.6 74.7-74.7 74.7zm146.4-194.3c0 14.9-12 26.8-26.8 26.8-14.9 0-26.8-12-26.8-26.8s12-26.8 26.8-26.8 26.8 12 26.8 26.8zm76.1 27.2c-1.7-35.9-9.9-67.7-36.2-93.9-26.2-26.2-58-34.4-93.9-36.2-37-2.1-147.9-2.1-184.9 0-35.8 1.7-67.6 9.9-93.9 36.1s-34.4 58-36.2 93.9c-2.1 37-2.1 147.9 0 184.9 1.7 35.9 9.9 67.7 36.2 93.9s58 34.4 93.9 36.2c37 2.1 147.9 2.1 184.9 0 35.9-1.7 67.7-9.9 93.9-36.2 26.2-26.2 34.4-58 36.2-93.9 2.1-37 2.1-147.8 0-184.8zM398.8 388c-7.8 19.6-22.9 34.7-42.6 42.6-29.5 11.7-99.5 9-132.1 9s-102.7 2.6-132.1-9c-19.6-7.8-34.7-22.9-42.6-42.6-11.7-29.5-9-99.5-9-132.1s-2.6-102.7 9-132.1c7.8-19.6 22.9-34.7 42.6-42.6 29.5-11.7 99.5-9 132.1-9s102.7-2.6 132.1 9c19.6 7.8 34.7 22.9 42.6 42.6 11.7 29.5 9 99.5 9 132.1s2.7 102.7-9 132.1z"></path></svg></i><span class="sr-only">Instagram</span></a>
		{* | <a href="https://www.instagram.com/slashnewsdotearth" target="_blank" rel="nofollow"><i><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="#E1306C" width="12" height="12" style="margin: 0px 0px 0 3px;"><path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z"/></svg></i><span class="sr-only">Instagram</span></a></li> *}
		{* <li><a href="https://www.facebook.com/slashdot" target="_blank" rel="nofollow"><i class="icon-facebook-squared"></i><span class="sr-only">Facebook</span></a></li>
		<li><a href="https://x.com/slashdot" target="_blank" rel="nofollow"><i><svg style="height:20px;width:20px;margin: 3px 4px 0 4px;" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" version="1.1" id="Layer_1" width="512px" height="512px" viewBox="0 0 512 512" enable-background="new 0 0 512 512" xml:space="preserve"><g><path fill="#000000" d="M486,392.599C486,443.97,443.97,486,392.599,486H119.401C68.03,486,26,443.97,26,392.599V119.401   C26,68.031,68.03,26,119.401,26h273.198C443.97,26,486,68.031,486,119.401V392.599z"/><path fill="#F0F0F1" d="M290.425,233.064l110.65-137.91h-32.05l-94.62,117.94l-94.63-117.94H74.125l147.45,183.78l-110.66,137.92   h32.05l94.63-117.95l94.64,117.95h105.65L290.425,233.064z M126.225,120.153h41.55l218,271.7h-41.55L126.225,120.153z"/></g></svg></i><span class="sr-only">Twitter</span></a></li>
		<li><a href="https://mastodon.cloud/@slashdot" target="_blank" rel="me nofollow"><i class="icon-mastodon-squared">
					<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 448 512"><path d="M433 179.11c0-97.2-63.71-125.7-63.71-125.7-62.52-28.7-228.56-28.4-290.48 0 0 0-63.72 28.5-63.72 125.7 0 115.7-6.6 259.4 105.63 289.1 40.51 10.7 75.32 13 103.33 11.4 50.81-2.8 79.32-18.1 79.32-18.1l-1.7-36.9s-36.31 11.4-77.12 10.1c-40.41-1.4-83-4.4-89.63-54a102.54 102.54 0 0 1-.9-13.9c85.63 20.9 158.65 9.1 178.75 6.7 56.12-6.7 105-41.3 111.23-72.9 9.8-49.8 9-121.5 9-121.5zm-75.12 125.2h-46.63v-114.2c0-49.7-64-51.6-64 6.9v62.5h-46.33V197c0-58.5-64-56.6-64-6.9v114.2H90.19c0-122.1-5.2-147.9 18.41-175 25.9-28.9 79.82-30.8 103.83 6.1l11.6 19.5 11.6-19.5c24.11-37.1 78.12-34.8 103.83-6.1 23.71 27.3 18.4 53 18.4 175z"/></svg>
				</i><span class="sr-only">Mastodon</span></a></li>
		<li><a href="https://bsky.app/profile/slashdot.org" target="_blank" rel="nofollow"><i><svg xmlns="http://www.w3.org/2000/svg" role="img" viewBox="0 0 24 24" id="Bluesky--Streamline-Simple-Icons.svg" height="20" width="20" style="margin: 3px 4px 0 4px;"><title>Bluesky</title><path d="M12 10.8c-1.087 -2.114 -4.046 -6.053 -6.798 -7.995C2.566 0.944 1.561 1.266 0.902 1.565 0.139 1.908 0 3.08 0 3.768c0 0.69 0.378 5.65 0.624 6.479 0.815 2.736 3.713 3.66 6.383 3.364 0.136 -0.02 0.275 -0.039 0.415 -0.056 -0.138 0.022 -0.276 0.04 -0.415 0.056 -3.912 0.58 -7.387 2.005 -2.83 7.078 5.013 5.19 6.87 -1.113 7.823 -4.308 0.953 3.195 2.05 9.271 7.733 4.308 4.267 -4.308 1.172 -6.498 -2.74 -7.078a8.741 8.741 0 0 1 -0.415 -0.056c0.14 0.017 0.279 0.036 0.415 0.056 2.67 0.297 5.568 -0.628 6.383 -3.364 0.246 -0.828 0.624 -5.79 0.624 -6.478 0 -0.69 -0.139 -1.861 -0.902 -2.206 -0.659 -0.298 -1.664 -0.62 -4.3 1.24C16.046 4.748 13.087 8.687 12 10.8Z" fill="rgb(17, 133, 254)" stroke-width="1"/></svg></i><span class="sr-only">Bluesky</span></a></li> *}
	</ul>
</nav>

</div>
</div>

<!-- Header area: END -->