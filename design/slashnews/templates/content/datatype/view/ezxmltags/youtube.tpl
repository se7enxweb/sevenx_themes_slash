{* A YouTube video in a story: a click-to-play picture instead of the player.
   An embedded player loads about 1 MB of YouTube's scripts per video as soon as the page opens; this shows the
   video's picture (loaded lazily) with a play button, and javascript/main.js puts the player in its place
   (youtube-nocookie.com, autoplay) only when the reader clicks. Without JavaScript the button is a link to the video. *}
{if $videoWidth|is_integer|not}{set $videoWidth = ezini( 'YoutubeSettings', 'DefaultWidth', 'embedtag.ini' )}{/if}
{if $videoHeight|is_integer|not}{set $videoHeight = ezini( 'YoutubeSettings', 'DefaultHeight', 'embedtag.ini' )}{/if}
{def $yt_id=$video|explode( '?' ).0|explode( '/' )|reverse.0}
{if $video|contains( 'v=' )}{set $yt_id=$video|explode( 'v=' ).1|explode( '&' ).0}{/if}
{set $yt_id=$yt_id|explode( '#' ).0|wash}
<div class="jvembed jvembed-youtube slash-yt" data-yt-id="{$yt_id}" data-yt-width="{$videoWidth|wash}" data-yt-height="{$videoHeight|wash}">
    <a class="slash-yt-play" href="https://www.youtube.com/watch?v={$yt_id}" target="_blank" rel="noopener" aria-label="Play the video">
        <img src="https://i.ytimg.com/vi/{$yt_id}/hqdefault.jpg" width="{$videoWidth|wash}" height="{$videoHeight|wash}" loading="lazy" decoding="async" alt="">
        <span class="slash-yt-button" aria-hidden="true"></span>
    </a>
</div>
{undef $yt_id}
