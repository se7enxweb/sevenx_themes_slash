{* Slashdot-style pagination navigator *}
{default page_uri_suffix=false()
         left_max=5
         right_max=5
         reverse_order=false()}
{default name=ViewParameter
         page_uri_suffix=false()
         left_max=$left_max
         right_max=$right_max
         reverse_order=$reverse_order}

{if $item_limit|gt(0)}
{let page_count=int( ceil( div( $item_count,$item_limit ) ) )
      current_page=min($:page_count,
                       int( ceil( div( first_set( $view_parameters.offset, 0 ),
                                       $item_limit ) ) ) )
      item_previous=sub( mul( $:current_page, $item_limit ),
                         $item_limit )
      item_next=sum( mul( $:current_page, $item_limit ),
                     $item_limit )

      left_length=min($ViewParameter:current_page,$:left_max)
      right_length=max(min(sub($ViewParameter:page_count,$ViewParameter:current_page,1),$:right_max),0)
      view_parameter_text=""
      offset_text=eq( ezini( 'ControlSettings', 'AllowUserVariables', 'template.ini' ), 'true' )|choose( '/offset/', '/(offset)/' )}
{* Create view parameter text with the exception of offset *}
{section loop=$view_parameters}
  {section-exclude match=$:key|eq('offset')}
    {section-exclude match=$:item|eq('')}
      {set view_parameter_text=concat($:view_parameter_text,'/(',$:key,')/',$:item)}
    {/section}

    {section show=$:page_count|gt(1)}

      <div class="row">
        <div class="paginate" id="fh-pag-div{if $position}-{$position}{/if}">
          <div class="menu2" id="fh-paginate{if $position}-{$position}{/if}">
          
          {* Older/Next button *}
          {if $ViewParameter:reverse_order}
            {* Reverse mode: Older is actually Previous chronologically *}
            {switch match=$:item_previous|lt(0) }
            {case match=0}
              <a class="prevnextbutact" href={concat($page_uri,$:item_previous|gt(0)|choose('',concat($:offset_text,$:item_previous)),$:view_parameter_text,$page_uri_suffix)|ezurl}>Older &raquo;</a>
            {/case}
            {case match=1}
              <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">Older &raquo;</a>
            {/case}
            {/switch}
          {else}
            {* Normal mode *}
            {switch match=and($:item_next|le( $item_count|sub(1) ) )}
            {case match=1}
              <a class="prevnextbutact" href={concat($page_uri,$:offset_text,$:item_next,$:view_parameter_text,$page_uri_suffix)|ezurl}>Older &raquo;</a>
            {/case}
            {case}
              <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">Older &raquo;</a>
            {/case}
            {/switch}
          {/if}
          
          {* First page if not shown in left pages *}
          {if $:current_page|gt($:left_max)}
            {if $ViewParameter:reverse_order}
              <span><a href={concat($page_uri,$:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_count}</a></span>
            {else}
              <span><a href={concat($page_uri,$:view_parameter_text,$page_uri_suffix)|ezurl}>1</a></span>
            {/if}
            {if sub($:current_page,$:left_length)|gt(1)}
              <span class="ellipsis">…</span>
            {/if}
          {/if}

          {* Left pages *}
          {section loop=$:left_length}
            {let page_offset=sum(sub($ViewParameter:current_page,$ViewParameter:left_length),$:index)}
            {if $ViewParameter:reverse_order}
              <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{sub($ViewParameter:page_count, $:page_offset)}</a></span>
            {else}
              <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_offset|inc}</a></span>
            {/if}
            {/let}
          {/section}

          {* Current page *}
          {if $ViewParameter:reverse_order}
            <span class="active">{sub($:page_count, $:current_page)}</span>
          {else}
            <span class="active">{$:current_page|inc}</span>
          {/if}

          {* Right pages *}
          {section loop=$:right_length}
            {let page_offset=sum($ViewParameter:current_page,1,$:index)}
            {if $ViewParameter:reverse_order}
              <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{sub($ViewParameter:page_count, $:page_offset)}</a></span>
            {else}
              <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_offset|inc}</a></span>
            {/if}
            {/let}
          {/section}

          {* Last page if not shown in right pages *}
          {if $:page_count|gt(sum($:current_page,$:right_max,1))}
            {if sum($:current_page,$:right_max,2)|lt($:page_count)}
              <span class="ellipsis">…</span>
            {/if}
            {if $ViewParameter:reverse_order}
              <span><a href={concat($page_uri,$:page_count|dec|gt(0)|choose('',concat($:offset_text,mul($:page_count|dec,$item_limit))),$:view_parameter_text,$page_uri_suffix)|ezurl}>1</a></span>
            {else}
              <span><a href={concat($page_uri,$:page_count|dec|gt(0)|choose('',concat($:offset_text,mul($:page_count|dec,$item_limit))),$:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_count}</a></span>
            {/if}
          {/if}

          {* Newer/Previous button *}
          {if $ViewParameter:reverse_order}
            {* Reverse mode: Newer is actually Next/Older chronologically *}
            {switch match=and($:item_next|le( $item_count|sub(1) ) )}
            {case match=1}
              <a class="prevnextbutact" href={concat($page_uri,$:offset_text,$:item_next,$:view_parameter_text,$page_uri_suffix)|ezurl}>&laquo; Newer</a>
            {/case}
            {case}
              <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">&laquo; Newer</a>
            {/case}
            {/switch}
          {else}
            {* Normal mode *}
            {switch match=$:item_previous|lt(0) }
            {case match=0}
              <a class="prevnextbutact" href={concat($page_uri,$:item_previous|gt(0)|choose('',concat($:offset_text,$:item_previous)),$:view_parameter_text,$page_uri_suffix)|ezurl}>&laquo; Newer</a>
            {/case}
            {case match=1}
              <a class="prevnextbutdis" href="#" onclick="{literal}return false;{/literal}">&laquo; Newer</a>
            {/case}
            {/switch}
          {/if}
          
          <span class="inactive more"></span>
          </div>
        </div>
      </div>

      {literal}
      <script>
        (function () {
          function initPaginationClickable() {
            var container = document.getElementById('fh-paginate');
            if (!container) return;
            var spans = container.querySelectorAll('span:not(.more):not(.active):not(.ellipsis)');
            spans.forEach(function (span) {
              var link = span.querySelector('a');
              if (!link) return;
              var href = link.getAttribute('href');
              if (!href) return;
              span.setAttribute('role', 'link');
              span.setAttribute('tabindex', '0');
              span.setAttribute('aria-label', link.textContent.trim());
              span.addEventListener('click', function (e) {
                if (e.target === link) return; /* let native anchor handle it */
                window.location.href = href;
              });
              span.addEventListener('keydown', function (e) {
                if (e.key === 'Enter' || e.key === ' ') {
                  e.preventDefault();
                  window.location.href = href;
                }
              });
            });
          }
          if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', initPaginationClickable);
          } else {
            initPaginationClickable();
          }
        }());
      </script>
      {/literal}

        {/section}

        {/let}
{/if}
        {/default}
    {/default}
