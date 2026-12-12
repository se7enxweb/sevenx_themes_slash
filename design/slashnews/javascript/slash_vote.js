/*!
 * sevenx_themes_slash: the vote without a page reload.
 *
 * Every vote control is a form (content/datatype/collect/ezdiggboxoption.tpl) that posts to contextual/action and
 * works without JavaScript (its <noscript> buttons). With JavaScript a click on the up or down arrow is sent to
 * ezjscore (ezjscore/call, digg::vote of sevenx_digg) with the form's own fields, the same service the form post
 * uses: the count and the arrow change at once. On a story list the page is then asked for again and the list is
 * laid out as the server returns it, so the story moves to exactly the place a full reload would give it; the
 * move is animated and the part of the list the reader looks at stays where it is.
 * Anonymous readers are sent to the login page. Any failure (no network, an HTTP error, an answer that is not the
 * expected JSON) posts the form as without JavaScript.
 *
 * Loaded through the ezjscore packer (pagelayout.tpl, ezscript_require). No library needed.
 *
 * Copyright (C) 1998 - 2026 7x and the Exponential Foundation. GNU General Public License v2.0 (or any later version).
 */
(function () {
    'use strict';

    var root = document.documentElement;
    if (!root.classList || !Element.prototype.closest) {
        return; // the arrows keep doing nothing more than before; nothing to enhance
    }
    // the arrows are links for JavaScript; without it the <noscript> buttons show (slash.css)
    root.classList.add('slash-js');

    var canFetch = !!(window.fetch && window.FormData && window.DOMParser);
    var ARROW = 'form[data-slash-vote] ul.article-digg a.article-up, form[data-slash-vote] ul.article-digg a.article-down';
    var PATH_UP = 'M13 12V20H11V12H4L12 4L20 12H13Z';
    var PATH_DOWN = 'M13 12H20L12 20L4 12H11V4H13V12Z';
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var statusBox = null;
    var statusTimer = null;
    var refreshing = null;

    function say(text, kind) {
        if (!text) {
            return;
        }
        if (!statusBox) {
            statusBox = document.createElement('div');
            statusBox.className = 'slash-vote-status';
            statusBox.setAttribute('role', 'status');
            statusBox.setAttribute('aria-live', 'polite');
            document.body.appendChild(statusBox);
        }
        statusBox.textContent = text;
        statusBox.className = 'slash-vote-status is-visible' + (kind ? ' is-' + kind : '');
        clearTimeout(statusTimer);
        statusTimer = setTimeout(function () {
            statusBox.className = 'slash-vote-status';
        }, 3000);
    }

    function field(form, name) {
        var input = form.querySelector('input[name="' + name + '"]');
        return input ? input.value : '';
    }

    // Exponential sets is_logged_in for a signed-in reader; the pages are cached for everyone, so ask the cookie
    function signedIn() {
        return /(?:^|;\s*)is_logged_in=true(?:;|$)/.test(document.cookie);
    }

    function loginURL() {
        var link = document.querySelector('a[href$="/user/login"], a[href*="/user/login?"], a[href^="https://login."]');
        return link ? link.href : '/user/login';
    }

    function callURL(form) {
        var base = (form.getAttribute('action') || '/contextual/action').replace(/contextual\/action\/?$/, '');
        return (base.charAt(base.length - 1) === '/' ? base : base + '/') + 'ezjscore/call';
    }

    // the way it always worked: post the form with the option and the action of the clicked arrow
    function postForm(form, undigg) {
        var name = form.getAttribute('data-slash-vote');
        var radios = form.querySelectorAll('input[type=radio][name="' + name + '"]');
        for (var i = 0; i < radios.length; i++) {
            radios[i].checked = radios[i].value === (undigg ? '1' : '0');
        }
        var action = document.createElement('input');
        action.type = 'hidden';
        action.name = 'ActionCollectDiggInformation';
        action.value = undigg ? 'UnDigg it' : 'Digg it';
        form.appendChild(action);
        HTMLFormElement.prototype.submit.call(form);
    }

    function formsOf(objectID) {
        return Array.prototype.filter.call(document.querySelectorAll('form[data-slash-vote]'), function (form) {
            return field(form, 'ContentObjectID') === String(objectID);
        });
    }

    // the arrow turns from up to down (dugg) or back; the comments link stays on the other side
    function showState(objectID, dugg, count) {
        formsOf(objectID).forEach(function (form) {
            var section = form.closest('.voting-section');
            var counter = section && section.nextElementSibling;
            if (typeof count === 'number' && counter && counter.classList.contains('vote-count')) {
                counter.textContent = count;
            }
            var arrow = form.querySelector('ul.article-digg a.article-up, ul.article-digg a.article-down');
            if (!arrow || typeof dugg !== 'boolean' || arrow.classList.contains('article-down') === dugg) {
                return;
            }
            var item = arrow.parentNode;
            var list = item.parentNode;
            var path = arrow.querySelector('path');
            arrow.classList.toggle('article-up', !dugg);
            arrow.classList.toggle('article-down', dugg);
            arrow.setAttribute('aria-label', dugg ? 'Vote down' : 'Vote up');
            arrow.setAttribute('href', dugg ? '/notice' : '#');
            if (path) {
                path.setAttribute('d', dugg ? PATH_DOWN : PATH_UP);
            }
            if (dugg) {
                list.appendChild(item);
            } else {
                list.insertBefore(item, list.firstElementChild);
            }
        });
    }

    function storiesOf(list) {
        var map = {};
        Array.prototype.forEach.call(list.querySelectorAll(':scope > article[data-fhid]'), function (article) {
            map[article.getAttribute('data-fhid')] = article;
        });
        return map;
    }

    // the story list as the server lays it out now; the stories already on the page are kept (their pictures stay
    // loaded) and only their vote parts are taken from the answer
    function relayout(list, fresh, objectID) {
        var old = storiesOf(list);
        var before = {};
        var anchor = null;
        var anchorTop = 0;
        Object.keys(old).forEach(function (id) {
            var top = old[id].getBoundingClientRect().top;
            before[id] = top;
            if (!anchor && id !== String(objectID) && old[id].getBoundingClientRect().bottom > 0) {
                anchor = old[id];
                anchorTop = top;
            }
        });

        var nodes = [];
        Array.prototype.forEach.call(fresh.childNodes, function (node) {
            var id = node.nodeType === 1 && node.matches('article[data-fhid]') ? node.getAttribute('data-fhid') : null;
            if (id && old[id]) {
                ['.voting-section', '.vote-count'].forEach(function (selector) {
                    var mine = old[id].querySelector(selector);
                    var theirs = node.querySelector(selector);
                    if (mine && theirs && mine.innerHTML !== theirs.innerHTML) {
                        mine.innerHTML = theirs.innerHTML;
                    }
                });
                nodes.push(old[id]);
                delete old[id];
            } else {
                var copy = document.importNode(node, true);
                if (id) {
                    copy.classList.add('slash-entering');
                }
                nodes.push(copy);
            }
        });
        list.replaceChildren.apply(list, nodes);

        // the story the reader looked at stays at the same height on the screen
        if (anchor && anchor.isConnected) {
            window.scrollBy(0, anchor.getBoundingClientRect().top - anchorTop);
        }
        if (reduceMotion) {
            return;
        }
        var moved = [];
        Array.prototype.forEach.call(list.querySelectorAll(':scope > article[data-fhid]'), function (article) {
            var id = article.getAttribute('data-fhid');
            if (!(id in before)) {
                return;
            }
            var shift = before[id] - article.getBoundingClientRect().top;
            if (Math.abs(shift) > 1) {
                article.style.transform = 'translateY(' + shift + 'px)';
                moved.push(article);
            }
        });
        if (!moved.length) {
            return;
        }
        list.getBoundingClientRect(); // the start positions, before the transition starts
        requestAnimationFrame(function () {
            moved.forEach(function (article) {
                article.classList.add('slash-moving');
                if (article.getAttribute('data-fhid') === String(objectID)) {
                    article.classList.add('slash-voted');
                }
                article.style.transform = '';
                article.addEventListener('transitionend', function done() {
                    article.removeEventListener('transitionend', done);
                    article.classList.remove('slash-moving');
                    setTimeout(function () {
                        article.classList.remove('slash-voted');
                    }, 600);
                });
            });
        });
    }

    // ask the server for the page again: the same URL, filters and page as a reload
    function refreshList(objectID) {
        var form = formsOf(objectID)[0];
        var list = form && form.closest('#firehoselist');
        if (!list || !canFetch) {
            return;
        }
        if (refreshing) {
            refreshing.abort();
        }
        refreshing = window.AbortController ? new AbortController() : null;
        list.setAttribute('aria-busy', 'true');
        fetch(window.location.href, { credentials: 'same-origin', cache: 'no-store', signal: refreshing ? refreshing.signal : undefined })
            .then(function (response) {
                if (!response.ok) {
                    throw new Error('HTTP ' + response.status);
                }
                return response.text();
            })
            .then(function (html) {
                var fresh = new DOMParser().parseFromString(html, 'text/html').getElementById('firehoselist');
                if (fresh && list.isConnected) {
                    relayout(list, fresh, objectID);
                }
            })
            .catch(function () { /* the counts are right already; the order follows on the next visit */ })
            .then(function () {
                list.removeAttribute('aria-busy');
            });
    }

    function vote(form, undigg) {
        if (!signedIn()) {
            window.location.href = loginURL();
            return;
        }
        if (!canFetch) {
            postForm(form, undigg);
            return;
        }
        var objectID = field(form, 'ContentObjectID');
        var data = new FormData(form);
        data.set(form.getAttribute('data-slash-vote'), undigg ? '1' : '0');
        data.set('ActionCollectDiggInformation', undigg ? 'UnDigg it' : 'Digg it');
        data.set('ezjscServer_function_arguments', 'digg::vote');
        var headers = { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' };
        var token = field(form, 'ezxform_token');
        if (token) {
            headers['X-CSRF-Token'] = token;
        }
        form.setAttribute('aria-busy', 'true');
        form.classList.add('is-pending');
        var done = function () {
            form.removeAttribute('aria-busy');
            form.classList.remove('is-pending');
        };
        fetch(callURL(form), { method: 'POST', body: data, headers: headers, credentials: 'same-origin' })
            .then(function (response) {
                if (!response.ok) {
                    throw new Error('HTTP ' + response.status);
                }
                return response.json();
            })
            .then(function (answer) {
                var result = answer && !answer.error_text ? answer.content : null;
                if (!result || typeof result !== 'object' || typeof result.ok !== 'boolean' || result.status === 'invalid') {
                    throw new Error('unexpected answer');
                }
                done();
                if (result.status === 'anonymous_not_allowed') {
                    window.location.href = loginURL();
                    return;
                }
                showState(objectID, result.dugg, result.count);
                say(result.message, result.ok ? 'ok' : 'notice');
                if (result.ok) {
                    refreshList(objectID);
                }
            })
            .catch(function () {
                done();
                postForm(form, undigg);
            });
    }

    function arrowOf(event) {
        return event.target && event.target.closest ? event.target.closest(ARROW) : null;
    }

    document.addEventListener('click', function (event) {
        var arrow = arrowOf(event);
        if (!arrow || event.button > 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) {
            return;
        }
        event.preventDefault();
        var form = arrow.closest('form');
        if (!form.classList.contains('is-pending')) {
            vote(form, arrow.classList.contains('article-down'));
        }
    });

    // the arrows are buttons for assistive technology: the space bar presses them too
    document.addEventListener('keydown', function (event) {
        if (event.key === ' ' && arrowOf(event)) {
            event.preventDefault();
            arrowOf(event).click();
        }
    });
}());
