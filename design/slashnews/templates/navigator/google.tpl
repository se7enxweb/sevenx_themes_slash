{default page_uri_suffix=false()
         left_max=6
         right_max=6}
{default name=ViewParameter
         page_uri_suffix=false()
         left_max=$left_max
         right_max=$right_max}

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

      <div class="menu2" id="fh-paginate">
          
          {* Previous/Newer button *}
          {switch match=$:item_previous|lt(0) }
          {case match=0}
            <a class="prevnextbutact" href={concat($page_uri,$:item_previous|gt(0)|choose('',concat($:offset_text,$:item_previous)),$:view_parameter_text,$page_uri_suffix)|ezurl}>« {"Newer"|i18n("design/standard/navigator")}</a>
          {/case}
          {case match=1}
            <a class="prevnextbutdis" href="#" onclick="return false;">« {"Newer"|i18n("design/standard/navigator")}</a>
          {/case}
          {/switch}
          
          {* First page if not shown in left pages *}
          {if $:current_page|gt($:left_max)}
            <span><a href={concat($page_uri,$:view_parameter_text,$page_uri_suffix)|ezurl}>1</a></span>
            {if sub($:current_page,$:left_length)|gt(1)}
              ...
            {/if}
          {/if}

          {* Left pages *}
          {section loop=$:left_length}
            {let page_offset=sum(sub($ViewParameter:current_page,$ViewParameter:left_length),$:index)}
            <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_offset|inc}</a></span>
            {/let}
          {/section}

          {* Current page *}
          <span class="active">{$:current_page|inc}</span>

          {* Right pages *}
          {section loop=$:right_length}
            {let page_offset=sum($ViewParameter:current_page,1,$:index)}
            <span><a href={concat($page_uri,$:page_offset|gt(0)|choose('',concat($:offset_text,mul($:page_offset,$item_limit))),$ViewParameter:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_offset|inc}</a></span>
            {/let}
          {/section}

          {* Last page if not shown in right pages *}
          {if $:page_count|gt(sum($:current_page,$:right_max,1))}
            {if sum($:current_page,$:right_max,2)|lt($:page_count)}
              ...
            {/if}
            <span><a href={concat($page_uri,$:page_count|dec|gt(0)|choose('',concat($:offset_text,mul($:page_count|dec,$item_limit))),$:view_parameter_text,$page_uri_suffix)|ezurl}>{$:page_count}</a></span>
          {/if}

          {* Next/Older button *}
          {switch match=and($:item_next|le( $item_count|sub(1) ) )}
          {case match=1}
            <a class="prevnextbutact" href={concat($page_uri,$:offset_text,$:item_next,$:view_parameter_text,$page_uri_suffix)|ezurl}>{"Older"|i18n("design/standard/navigator")} »</a>
          {/case}
          {case}
            <a class="prevnextbutdis" href="#" onclick="return false;">{"Older"|i18n("design/standard/navigator")} »</a>
          {/case}
          {/switch}
          
          <span class="inactive more"></span>
      </div>


        {/section}

        {/let}
{/if}
        {/default}
    {/default}