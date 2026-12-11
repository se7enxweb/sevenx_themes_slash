{* Folder - Full view *}

{* set-block scope=root variable=cache_ttl}0{/set-block *}

{def $fetch_limit = 260
     $page_limit = 30
     $classes = array( 'link','category','article', 'image', 'user', 'folder', 'feedback_form', 'bug_report_form' )
     $children = array()
     $children_count = ''
     $childNodes = array()
     $currentUserID=fetch( 'user', 'current_user' ).contentobject.id
}

{if le( $node.depth, '3')}
  {set $classes=array( 'link','category','article','image', 'user', 'folder' )}
{/if}
{if and( $node.node_id|eq( 12 ), le( $node.depth, '3') )}
  {set $classes=array( 'link', 'article', 'image', 'user' )}
{/if}

{def $parent_node_id=$node.node_id}

{if $node.node_id|eq('687')}
  {set $parent_node_id=687}
{elseif $node.node_id|eq('277')}
  {set $parent_node_id=687}
{/if}

{set $children=fetch( 'content', 'list', hash( 'parent_node_id', $parent_node_id,
                                               'offset', $view_parameters.offset,
                                               'class_filter_type', 'include',
                                               'class_filter_array', $classes,
                                               'sort_by', array( 'priority', false() ),
                                               'limit', $page_limit ) )
     $children_count=fetch( content, 'list_count', hash( 'parent_node_id', $parent_node_id,
                                                         'class_filter_type', 'include',
                                                         'class_filter_array', $classes ) )}
{*
{def $total_count=0
     $total_diggs=0}

    {foreach $children as $index => $child}
<b>{$index}</b>
     {set $total_count=fetch( 'contextual', 'collected_digg_info_count_list', hash( 'object_attribute_id', $child.data_map.diggs.attribute_original_id ) )
          $total_diggs=$total_count[0]}
     {set $childNodes=$childNodes|append( array( $total_diggs, $child ) )}
     {if $index|eq($fetch_limit)}{break}{/if}
    {/foreach}
*}
    {* set $childNodes=$childNodes|arsort(SORT_NUMERIC) *}

{* include uri='design:parts/page_header_google_ads.tpl' *}

<div class="border-box">
<div class="border-tl"><div class="border-tr"><div class="border-tc"></div></div></div>
<div class="border-ml"><div class="border-mr"><div class="border-mc float-break">

<div class="content-view-full">
    <div class="class-folder">

        <div class="attribute-header">
            <h2 class="section-title" style="text-transform: capitalize;">{attribute_view_gui attribute=$node.data_map.name}</h2>
        </div>

	{* include uri='design:parts/page_nav_sidebar.tpl' *}
<div class="section-description">
	{if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
            {if and( is_set( $node.object.data_map.short_description ), $node.object.data_map.short_description.has_content)}
                <div class="attribute-short">
                    {attribute_view_gui attribute=$node.data_map.short_description}
                </div>
            {/if}
        {/if}

        {if $node.object.data_map.description.has_content}
            <div class="attribute-long rich-text">
                {attribute_view_gui attribute=$node.data_map.description}
            </div>
        {/if}
</div>
        {*if $node.object.data_map.show_children.data_int *}

    <div class="container">
      <div class="poweredby-text">
        <div>
          Powered by
          <a href="/ezinfo/about" title="Exponential CMS Open Source Web Content Management" class="link">
            Exponential
          </a>
        </div>
        <div class="attribute-image-powered-by">
          <a href="https://exponential.earth">
            <img src={"images/content/logos/powered-by-logo-exponential.png"|ezdesign} width="339" height="106"
              style="height: 3rem; width: 10rem; margin-top: 0.21rem; border: 0px;" alt="Powered By: Exponential">
          </a>
        </div>
      </div>
      <div class="site-validation-badges" style="text-align: center; padding: 1rem 0; background: rgba(0,0,0,0.02); border-radius: 8px; margin: 1rem 0;">
        {def $current_url = concat('https://', ezini('SiteSettings', 'SiteURL'), $module_result.uri)}

        <p style="font-size: 0.875rem; font-weight: 500; margin: 0 0 1rem 0; color: var(--text-primary, #333); word-wrap: break-word; overflow-wrap: break-word; max-width: 100%;">
          W3C validated &amp; accessibility tested
        </p>

        <div style="display: flex; gap: 1rem; justify-content: center; align-items: center; flex-wrap: wrap; padding: 0.5rem;">

          {* W3C HTML5 Validator Badge *}
          <a href="https://validator.w3.org/nu/?doc={$current_url|urlencode}"
             target="_blank"
             rel="noopener noreferrer"
             title="Click to validate this page's HTML5 markup with W3C validator - ensures semantic structure and standards compliance"
             style="display: inline-block; text-decoration: none; transition: transform 0.2s;">
            <img src="https://www.w3.org/html/logo/badge/html5-badge-h-solo.png"
                 width="48"
                 height="48"
                 alt="Valid HTML5 - Click to verify"
                 style="border: 0; display: block;">
            <span class="sr-only">HTML5</span>
          </a>

          {* W3C CSS Validator Badge *}
          <a href="https://jigsaw.w3.org/css-validator/validator?uri={$current_url|urlencode}"
             target="_blank"
             rel="noopener noreferrer"
             title="Click to validate this page's CSS with W3C CSS validator - ensures standards-compliant styling"
             style="display: inline-block; text-decoration: none; transition: transform 0.2s;">
            <img src="https://jigsaw.w3.org/css-validator/images/vcss-blue"
                 width="88"
                 height="31"
                 alt="Valid CSS - Click to verify"
                 style="border: 0; display: block; margin: 0 auto;">
            <span class="sr-only">CSS3</span>
          </a>

          {* WCAG 2.1 Level AA Badge *}
          <a href="https://wave.webaim.org/report#/{$current_url|urlencode}"
             target="_blank"
             rel="noopener noreferrer"
             title="Click to check this page's accessibility with WAVE - evaluates WCAG 2.1 Level AA compliance"
             style="display: inline-block; text-decoration: none; transition: transform 0.2s;">
            <img src="https://www.w3.org/WAI/WCAG21/wcag2.1AA-blue-v.svg"
                 width="88"
                 height="31"
                 alt="WCAG 2.1 Level AA Compliant - Click to verify"
                 style="border: 0; display: block; margin: 0 auto;">
            <span class="sr-only">Accessibility</span>
          </a>

        </div>

        {undef $current_url}
      </div>
      <div class="hosting-sponsor">
        <p style="font-size: 0.875rem;">Proudly hosted by:</p>
        <a href="https://se7enx.com" class="footer-logo" aria-label="Visit se7enx.com web hosting">
          <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" id="sevenx-icon"
            data-name="7x Icon" viewBox="0 0 400 400" width="65" height="65">
            <defs>
              <style>
                {literal}
                  .cls-1 {
                    filter: url(#drop-shadow-1);
                  }

                  .cls-2 {
                    fill: #ec7324;
                  }

                {/literal}
              </style>
              <filter id="drop-shadow-1" x="6.55" y="31.27" width="388.56" height="344.16" filterUnits="userSpaceOnUse">
                <feOffset dx=".8" dy="3.21" />
                <feGaussianBlur result="blur" stdDeviation="2.3" />
                <feFlood flood-color="#010101" flood-opacity=".3" />
                <feComposite in2="blur" operator="in" />
                <feComposite in="SourceGraphic" in2="blur" operator="over" />
              </filter>
            </defs>
            <g class="cls-1">
              <g>
                <path class="cls-2" d="M12.73,222.3L200,35.03l187.27,187.27h-42.06L199.15,76.24,53.21,222.3H12.73Z" />
                <path class="cls-2"
                  d="M202.55,364.97l142.67-142.55h-40.85l-102.3,102.3-102.3-102.42h-45.21l148,142.67Z" />
                <path class="cls-2" d="M202.55,121.82l101.21,101.21H100l102.55-101.21Z" />
              </g>
            </g>
          </svg>
        </a>
      </div>
    </div>
  </div>
  <div class="footer-bar">
    <div class="tooltip">
      <span class="icon">π</span>
      <span class="content">
        {def $hostname  = ezsys( 'hostname' )
             $timestamp = currentdate()
             $version   = '6.0.12gh'
             $language  = ezini( 'RegionalSettings', 'Locale', 'site.ini' )}

Rendered on {$hostname}
at {$timestamp|datetime( 'custom', '%Y-%m-%d %H:%i:%s %T' )}
running Exponential {$version}
language code: {$language}

{undef $hostname $timestamp $version $language}
      </span>
    </div>
  </div>

    	<div class="content-view-children float-break generic-content-list">
    	    {foreach $children as $index => $child}
                {if and($node.node_id|eq( 828 ), $index|eq( 0 ) )}
	 	    <form name="children" method="post" action={'content/action'|ezurl}>
		    	 <input type="hidden" name="ContentNodeID" value="{$node.node_id}">
			 <input type="hidden" name="ContentObjectID" value="{$node.contentobject_id}">
	 		 <input type="hidden" name="NodeID" value="{$node.node_id}">
	 		 <input type="hidden" name="ClassID" value="31">
	 		 <input type="submit" name="NewButton" value="Upload New Story Image" id="btn-submit" style="width:70%"/>
         	    </form>
		{/if}
                {node_view_gui view=line content_node=$child current_node=$node currentUserID=$currentUserID}
            {* {delimiter}
             	  {include uri='design:content/datatype/view/ezxmltags/separator.tpl'}
         	{/delimiter} *}
             {/foreach}
	  </div>    


    	    {*
            <div class="content-view-children gallery-items-main">
                {foreach $children as $child }
                    {node_view_gui view='line' content_node=$child}
                {/foreach}
            </div>
	    *}

            {include name=navigator
                     uri='design:navigator/google.tpl'
                     page_uri=$node.url_alias
                     item_count=$children_count
                     view_parameters=$view_parameters
                     item_limit=$page_limit}
    </div>
</div>

</div></div></div>
<div class="border-bl"><div class="border-br"><div class="border-bc"></div></div></div>
</div>
