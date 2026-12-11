{* Quote/message bar header component *}
{if eq( ezini( 'folder', 'SummaryInFullView', 'content.ini' ), 'enabled' )}
{* {$current_node.node_id}   *}
{if array('277','6658')|contains( $current_node.node_id )}
    <div class="message-bar" id="firehose-message-tray">
      <span class="icon-quote-left"></span>
        Direction:
        <a href="/all/upcoming" class="link underlined" aria-label="View upcoming stories">upcoming</a> and
        <a href="/all/(dir)/0" class="link underlined">top</a> or go
        back to read the <a class="link" href="/">home page</a>
    </div>
  {elseif $current_node.node_id|eq( 2 )}
    <div class="message-bar" id="firehose-message-tray">
      <span class="icon-quote-left"></span>
        Surprize! You are reading the SlashNews secret special section. You can also read stories by category, or go back to read the <a class="link" href="/">home page</a>
    </div>    
    {elseif $current_node.object.data_map.short_description.has_content}
    <div class="message-bar" id="firehose-message-tray">
      <span class="icon-quote-left"></span>
      {attribute_view_gui attribute=$current_node.data_map.short_description}

      {* <p>
        
          
          Follow <a href="//slashdot.org/blog">Slashdot blog</a> updates by <a href="http://feeds.feedburner.com/SlashdotSitenews">subscribing to our blog RSS feed</a>
        
      </p> *}
    </div>
  {/if}
{/if}
