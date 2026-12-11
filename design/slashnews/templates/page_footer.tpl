{def $startyear=2025
     $current_date=currentdate()
     $days_back=array(0, 1, 2, 3, 4, 5, 6, 7)
     $day_names=array('Today', 'Friday', 'Thursday', 'Wednesday', 'Tuesday', 'Monday', 'Sunday', 'Saturday')}

<footer id="fhft" class="grid_24 nf">
<div id="logo_nf" class="fleft">
  <a href="/" aria-label="SlashNews footer logo" style="font-size: 1.32rem !important;"><span>./SlashNews</span></a>
</div>
<nav aria-label="Firehose footer">
    {* <ul id="pagination-controls">
      {foreach $days_back as $index => $days_ago}
        {def $date_timestamp=sub($current_date, mul($days_ago, 86400))
              $date_string=$date_timestamp|datetime('custom', '%Y%m%d')}
        <li class="fleft">
          <a href="/?issue={$date_string}">{$day_names[$index]}</a>
        </li>
        {undef $date_timestamp $date_string}
      {/foreach}
    </ul>
    <script>{literal} /* fh_pag_update() */{/literal}</script>
  *}
  {* Determine if we're in a valid category context for submission *}
  {def $categories_node_id = 687
        $images_node = fetch('content', 'node', hash('node_id', fetch('content', 'node', hash('node_path', '/c/images')).node_id))
        $images_node_id = cond(is_set($images_node.node_id), $images_node.node_id, 0)
        $is_in_category = and(is_set($current_node.path_array), 
                              $current_node.path_array|contains($categories_node_id),
                              ne($current_node.node_id, $categories_node_id))
        $can_submit_here = and($is_in_category, $current_user.is_logged_in)
        $submit_class = cond(eq($current_node.node_id, $images_node_id), 'image', 'story')}
  
  <ul class="fright submitstory">
      <li class="fright">
        {if $can_submit_here}
          {* User is logged in AND in a valid category subcategory - show submit form *}
          <form method="post" action={"content/action"|ezurl} style="display: inline;">
            <input type="hidden" name="ClassIdentifier" value="{$submit_class}">
            <input type="hidden" name="NodeID" value="{$current_node.node_id}">
            <input type="hidden" name="ContentLanguageCode" value="{ezini('RegionalSettings', 'Locale', 'site.ini')}">
            <button type="submit" name="NewButton" style="background: none; border: none; color: inherit; cursor: pointer; font: inherit; padding: 0; text-decoration: underline;">Submit<span class="opt"> Story</span></button>
          </form>
        {elseif $current_user.is_logged_in}
          {* User is logged in but NOT in a valid category - link to categories page *}
          <a href={" /c"|ezurl} aria-label="Submit a story - select a category first">Submit<span class="opt"> Story</span></a>
        {else}
          {* User not logged in - show link to categories page to submit *}
          <a href={"/c"|ezurl} aria-label="Submit a story - login required">Submit<span class="opt"> Story</span></a>
        {/if}
      </li>
  </ul>
  {undef $categories_node_id $images_node $images_node_id $is_in_category $can_submit_here $submit_class}
    </nav>
</footer>

<footer id="ft" class="grid_24" style="margin-top: 0.41rem;position:relative; left: -1rem;">
<nav class="grid_10" aria-label="Footer">
  <ul>
    <li><a href="/about/faq">FAQ</a></li>
    <li><a href="/lists">Lists</a></li>
    <li><a href="/tools">Tools</a></li>
    <li><a href="/show">Show</a></li>
    <li><a href="/comments">Comments</a></li>
    <li><a href="/past" aria-label="Footer link to past stories">Past</a></li>
    <li><a href="/about">About</a></li>
    <li><a href="/about/contact">Contact</a></li>
    <li><a href="/about/legal/terms">Terms</a></li>
    <li><a href="/about/legal/privacy">Privacy Statement</a></li>
    <li><a href="/about/advertising">Advertising</a></li>
    <li><a href="/about/credit">Credits</a></li>
  </ul>
</nav>
<br>
</footer>
	
<div class="overlay"></div>
<div class="modal-box">
    <a href="#" id="close-modal">Close</a>
    <div class="modal-content">
    </div>
    <footer>
    </footer>
</div>

<div id="modal_cover" class="hide" onclick="{literal}hide_modal_box(); return false;{/literal}" tabindex="0" role="button" aria-label="Close modal" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32){hide_modal_box(); return false;}{/literal}"></div>
<div id="modal_box" class="hide">
      <div id="modal_box_content"></div>
      <header class="n">
                  <span class="fadeout"></span>
                  <span class="fadeoutfade"></span>
		  <span class="pf"><a class="ico close" onclick="{literal}hide_modal_box(); return false;{/literal}" onkeypress="{literal}if(event.keyCode===13||event.keyCode===32){hide_modal_box(); return false;}{/literal}" href="#"><span>Close</span></a></span>
		  <h2 class="pf" id="logo"><a href="/">SlashNews</a><span id="preference_title"></span></h2>
      </header>
</div>

{include uri='design:parts/quotes.tpl' node=$current_node}

<footer class="footer-main">
  <div class="footer-top"><div class="container1"></div></div>
  <div class="grid_14 tright tm" style="padding-top: 1.0rem;"><span class="nobr">Copyright &copy; {$startyear} - {currentdate()|datetime( 'custom', '%Y' )} {ezini( 'SlashThemeSettings', 'CopyrightHolder', 'slash.ini' )|wash}.</span></div>
  <div class="grid_14 tright tm sn-poweredby"><span>Powered by <a href="https://project.slashnews.earth/">slash</a>, <a href="https://clone.digg.one/">diggClone</a> and <a href="https://exponential.earth/">Exponential 6.0.15</a></span></div>
  <div class="grid_14 tright tm" style="padding-bottom: 2.3rem;"><span class="nobr">All Rights Reserved. Except where otherwise noted.</span></div>

  <div class="footer-bar">
    <div class="tooltip">
      <span class="icon">π</span>
      <span class="content">
        {def $hostname  = ezsys( 'hostname' )
    	     $timestamp = currentdate()
    	     $version   = '6.0.15'
    	     $language  = ezini( 'RegionalSettings', 'Locale', 'site.ini' )}

Rendered on {$hostname}
at {$timestamp|datetime( 'custom', '%Y-%m-%d %H:%i:%s %T' )}
running Exponential {$version}
language code: {$language}

{undef $hostname $timestamp $version $language}
      </span>
    </div>
  </div>
</footer>