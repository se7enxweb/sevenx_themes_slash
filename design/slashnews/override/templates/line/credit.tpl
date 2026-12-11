{* Folder - Credit - Line view *}

<footer class="footer-main">
        <h3 class="generic-content-title" style="text-transform: capitalize;"><a href={$node.url_alias|ezurl} class="link">{$node.name|wash()}</a></h3>
        {section show=$node.data_map.short_description.content.is_empty|not}
            <div class="attribute-short">
                {attribute_view_gui attribute=$node.data_map.short_description}
            </div>
        {/section}
{*
  <div class="footer-top">
    <div class="container">
      <form method="post" action="/content/search" class="search-box">
        <label for="footer-search" class="form-label"> Search: </label>
        <input type="hidden" name="SubTreeArray" value="710">
        <input type="text" id="footer-search" name="SearchText" class="form-control" aria-label="Search">
        <input class="btn" name="SearchButton" type="submit" value="Search">
      </form>
    </div>
  </div>
*}
 <div class="footer-bottom">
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
</footer>