// Use IIFE to avoid redeclaration errors if script loads multiple times
(function() {
  // Skip if already initialized
  if (window.HND) return;

  window.HND = {
  // Initialize all HND features
  init() {
    this.initMenuToggle();
    this.initTheme();
    this.initModal();
    this.initScrollToTop();
    this.initFontSizeSettings();
    this.initCommentFilters();
  },

  // Hamburger menu toggle
  initMenuToggle() {
    const hamburgerBtn = document.querySelector(".hamburger-btn");
    const nav = document.querySelector(".nav");

    if (!hamburgerBtn || !nav) return;

    hamburgerBtn.addEventListener("click", () => {
      const isOpen = nav.classList.toggle("open");
      hamburgerBtn.setAttribute("aria-expanded", isOpen);
    });
  },
  // Theme toggle (dark/light/system)
  initTheme() {
    const html = document.documentElement;
    const themeToggles = document.querySelectorAll(".dark-mode-btn");
    const themeSelect = document.getElementById("themeSelect");

    const STORAGE_KEY = "themePreference";
    const mediaQuery = window.matchMedia("(prefers-color-scheme: dark)");

    //  Get & Apply Theme
    const getSystemTheme = () => (mediaQuery.matches ? "dark" : "light");

    const applyTheme = (theme) => {
      const finalTheme = theme === "system" ? getSystemTheme() : theme;
      html.dataset.theme = finalTheme;

      // Sync controls
      themeToggles.forEach((btn) =>
        btn.setAttribute("aria-pressed", finalTheme === "dark"),
      );

      if (themeSelect) {
        themeSelect.value = theme;
      }
    };

    //  Init
    const savedTheme = localStorage.getItem(STORAGE_KEY) || "light";

    applyTheme(savedTheme);

    // Toggle buttons
    themeToggles.forEach((btn) => {
      btn.addEventListener("click", () => {
        const current = html.dataset.theme;
        const next = current === "dark" ? "light" : "dark";

        localStorage.setItem(STORAGE_KEY, next);
        applyTheme(next);
      });
    });

    // Select dropdown
    if (themeSelect) {
      themeSelect.addEventListener("change", (e) => {
        const value = e.target.value;
        localStorage.setItem(STORAGE_KEY, value);
        applyTheme(value);
      });
    }

    // React to system changes
    mediaQuery.addEventListener("change", () => {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === "system") {
        applyTheme("system");
      }
    });
  },
  // Modal functionality
  initModal() {
    const openButtons = Array.from(
      document.querySelectorAll('[data-toggle="modal"]'),
    );

    openButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        const targetSelector = btn.getAttribute("data-target");
        const modalBackdrop = document.querySelector(targetSelector);

        if (!modalBackdrop) return;

        // Toggle: if modal is open, close it; if closed, open it
        if (modalBackdrop.classList.contains("active")) {
          this.closeModal(modalBackdrop);
        } else {
          this.openModal(modalBackdrop);
        }
      });
    });

    // Close modal buttons
    document.addEventListener("click", (e) => {
      if (
        e.target.matches(".modal-close") ||
        e.target.closest(".modal-close")
      ) {
        const modalBackdrop = e.target.closest(".modal-backdrop");
        if (modalBackdrop) {
          this.closeModal(modalBackdrop);
        }
      }
    });

    // Click outside modal
    document.addEventListener("click", (e) => {
      if (e.target.classList.contains("modal-backdrop")) {
        this.closeModal(e.target);
      }
    });

    // ESC key
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        const activeModal = document.querySelector(".modal-backdrop.active");
        if (activeModal) {
          this.closeModal(activeModal);
        }
      }
    });
  },
  openModal(modalBackdrop) {
    modalBackdrop.classList.add("active");
    modalBackdrop.setAttribute("aria-hidden", "false");
    document.body.style.overflow = "hidden";
  },
  closeModal(modalBackdrop) {
    modalBackdrop.classList.remove("active");
    modalBackdrop.setAttribute("aria-hidden", "true");
    document.body.style.overflow = "";
  },
  // Scroll to top
  initScrollToTop() {
    const scrollBtn = document.getElementById("scrollToTop");
    if (!scrollBtn) return;

    const toggleScrollBtn = () => {
      if (window.scrollY > 300) {
        scrollBtn.classList.add("show");
      } else {
        scrollBtn.classList.remove("show");
      }
    };

    toggleScrollBtn(); // initial check
    window.addEventListener("scroll", toggleScrollBtn);

    scrollBtn.addEventListener("click", () => {
      window.scrollTo({ top: 0, behavior: "smooth" });
    });
  },
  // Font size settings
  initFontSizeSettings() {
    const html = document.documentElement;
    const fontSizeSelect = document.getElementById("fontSizeSelect");

    const STORAGE_KEY = "fontSizeScale";

    //  Restore saved font size
    const savedFontScale = localStorage.getItem(STORAGE_KEY);

    if (savedFontScale) {
      document.documentElement.style.setProperty(
        "--font-size-scale",
        savedFontScale,
      );

      // Sync UI only if select exists
      if (fontSizeSelect) {
        fontSizeSelect.value = savedFontScale;
      }
    }

    //  Handle UI changes (optional)
    if (!fontSizeSelect) return;

    fontSizeSelect.addEventListener("change", (e) => {
      const scale = e.target.value;

      document.documentElement.style.setProperty("--font-size-scale", scale);
      localStorage.setItem(STORAGE_KEY, scale);
    });
  },

  // Toggle reply form for comments
  toggleReplyForm(nodeId) {
    const form = document.getElementById(`reply_form_${nodeId}`);
    
    if (form) {
      form.submit();
    }
  },

  // Comment filter functionality - Exact Slashdot behavior
  initCommentFilters() {
    const list = document.querySelector('.besttabslist');
    
    if (!list) return;
    
    list.addEventListener('click', (e) => {
      if (e.target.tagName === 'A') {
        e.preventDefault();
        
        // Update active state
        list.querySelectorAll('li').forEach(li => li.classList.remove('active'));
        e.target.closest('li').classList.add('active');
        
        const filter = e.target.dataset.filter;
        
        // Filter comments based on type
        this.filterCommentsByType(filter);
      }
    });

    // Load All Comments button
    const loadAllBtn = document.getElementById('d2loadall');
    if (loadAllBtn) {
      loadAllBtn.addEventListener('click', (e) => {
        e.preventDefault();
        
        // Show all comments (remove any hidden class)
        const allComments = document.querySelectorAll('.comment-item');
        allComments.forEach(comment => {
          comment.style.display = 'list-item';
        });
        
        // Update counts
        const fullCount = document.getElementById('ccw-full-count');
        const abbrCount = document.getElementById('ccw-abbr-count');
        const hiddenCount = document.getElementById('ccw-hidden-count');
        
        if (fullCount && allComments.length) {
          fullCount.textContent = allComments.length;
          if (abbrCount) abbrCount.textContent = '0';
          if (hiddenCount) hiddenCount.textContent = '0';
        }
        
        console.log('Loaded all comments');
      });
    }

    // Threshold slider
    const slider = document.getElementById('comment-threshold-slider');
    if (slider) {
      slider.addEventListener('input', (e) => {
        const threshold = parseInt(e.target.value);
        this.filterCommentsByThreshold(threshold);
      });
      
      // Initialize slider at position 0 on page load
      slider.value = 0;
      this.filterCommentsByThreshold(0);
    }
  },

  // Filter comments by threshold (score) - Slashdot behavior
  filterCommentsByThreshold(threshold) {
    const comments = document.querySelectorAll('.comment-item');
    let fullCount = 0;
    let abbrCount = 0;
    let hiddenCount = 0;
    
    comments.forEach(comment => {
      // Get the score from the comment (if available)
      const scoreElement = comment.querySelector('.score');
      const scoreText = scoreElement ? scoreElement.textContent : '';
      const scoreMatch = scoreText.match(/Score:\s*(\d+)/);
      const score = scoreMatch ? parseInt(scoreMatch[1]) : 0;
      
      // Remove all display classes first
      comment.classList.remove('abbrev', 'abbreviated', 'hidden');
      comment.style.display = 'list-item';
      
      // Progressive filtering - slider has positions: -1, 0, 1, 2, 3, 4, 5
      if (threshold < 0) {
        // Position -1: Show all comments full
        fullCount++;
      } else if (threshold === 0) {
        // Position 0: Score >= 3 full, Score 1-2 abbreviated, Score 0 hidden
        if (score >= 3) {
          fullCount++;
        } else if (score >= 1) {
          comment.classList.add('abbrev');
          abbrCount++;
        } else {
          comment.classList.add('hidden');
          hiddenCount++;
        }
      } else if (threshold === 1) {
        // Position 1: Score >= 4 full, Score 2-3 abbreviated, Score 0-1 hidden
        if (score >= 4) {
          fullCount++;
        } else if (score >= 2) {
          comment.classList.add('abbrev');
          abbrCount++;
        } else {
          comment.classList.add('hidden');
          hiddenCount++;
        }
      } else if (threshold === 2) {
        // Position 2: Score >= 5 full, Score 3-4 abbreviated, Score 0-2 hidden
        if (score >= 5) {
          fullCount++;
        } else if (score >= 3) {
          comment.classList.add('abbrev');
          abbrCount++;
        } else {
          comment.classList.add('hidden');
          hiddenCount++;
        }
      } else if (threshold === 3) {
        // Position 3: Score >= 5 full, Score 4 abbreviated, Score 0-3 hidden
        if (score >= 5) {
          fullCount++;
        } else if (score >= 4) {
          comment.classList.add('abbrev');
          abbrCount++;
        } else {
          comment.classList.add('hidden');
          hiddenCount++;
        }
      } else {
        // Position 4+: Score >= 5 full, all others hidden
        if (score >= 5) {
          fullCount++;
        } else {
          comment.classList.add('hidden');
          hiddenCount++;
        }
      }
    });
    
    // Update counter display
    const fullCountEl = document.getElementById('ccw-full-count');
    const abbrCountEl = document.getElementById('ccw-abbr-count');
    const hiddenCountEl = document.getElementById('ccw-hidden-count');
    
    if (fullCountEl) fullCountEl.textContent = fullCount;
    if (abbrCountEl) abbrCountEl.textContent = abbrCount;
    if (hiddenCountEl) hiddenCountEl.textContent = hiddenCount;
    
    console.log(`Threshold: ${threshold}, Full: ${fullCount}, Abbr: ${abbrCount}, Hidden: ${hiddenCount}`);
  },

  // Filter comments by type/tag - Slashdot filter bar behavior
  filterCommentsByType(filterType) {
    const comments = document.querySelectorAll('.comment-item');
    let visibleCount = 0;
    let hiddenCount = 0;
    
    comments.forEach(comment => {
      // Remove any threshold-based classes first
      comment.classList.remove('abbrev', 'abbreviated', 'hidden', 'filter-hidden');
      
      if (filterType === 'all') {
        // Show all comments in full
        comment.style.display = 'list-item';
        visibleCount++;
      } else {
        // Get comment data for filtering
        const title = comment.querySelector('.title h4')?.textContent.toLowerCase() || '';
        const body = comment.querySelector('.commentBody')?.textContent.toLowerCase() || '';
        const combined = title + ' ' + body;
        const scoreEl = comment.querySelector('.score');
        const scoreText = scoreEl?.textContent || '';
        const scoreMatch = scoreText.match(/Score:\s*(\d+)/);
        const score = scoreMatch ? parseInt(scoreMatch[1]) : 0;
        
        let shouldShow = false;
        
        // Broader keyword matching for each filter type
        if (filterType === 'insightful') {
          // Show high-scoring comments or those with insightful keywords
          shouldShow = score >= 4 || 
                      combined.includes('insightful') || 
                      combined.includes('insight') ||
                      combined.includes('perspective') ||
                      combined.includes('understand') ||
                      combined.includes('analysis') ||
                      combined.includes('thought');
        } else if (filterType === 'informative') {
          // Show comments with informative content or links/sources
          shouldShow = score >= 3 ||
                      combined.includes('informative') || 
                      combined.includes('information') ||
                      combined.includes('data') ||
                      combined.includes('fact') ||
                      combined.includes('source') ||
                      combined.includes('http') ||
                      combined.includes('github') ||
                      combined.includes('project');
        } else if (filterType === 'interesting') {
          // Show mid-scoring comments or interesting keywords
          shouldShow = score >= 2 ||
                      combined.includes('interesting') || 
                      combined.includes('interest') ||
                      combined.includes('fascinating') ||
                      combined.includes('curious') ||
                      combined.includes('wonder');
        } else if (filterType === 'funny') {
          // Show comments with humor keywords
          shouldShow = combined.includes('funny') || 
                      combined.includes('lol') ||
                      combined.includes('haha') ||
                      combined.includes('humor') ||
                      combined.includes('joke') ||
                      combined.includes('!') && score >= 1;
        }
        
        if (shouldShow) {
          comment.style.display = 'list-item';
          visibleCount++;
        } else {
          comment.style.display = 'none';
          comment.classList.add('filter-hidden');
          hiddenCount++;
        }
      }
    });
    
    // Reset slider to show all comments
    const slider = document.getElementById('comment-threshold-slider');
    if (slider) {
      slider.value = 0;
    }
    
    // Update counters
    const fullCountEl = document.getElementById('ccw-full-count');
    const abbrCountEl = document.getElementById('ccw-abbr-count');
    const hiddenCountEl = document.getElementById('ccw-hidden-count');
    
    if (fullCountEl) fullCountEl.textContent = visibleCount;
    if (abbrCountEl) abbrCountEl.textContent = '0';
    if (hiddenCountEl) hiddenCountEl.textContent = hiddenCount;
    
    console.log(`Filter: ${filterType}, Showing: ${visibleCount}, Hidden: ${hiddenCount}`);
  },
};

// Initialize all HND features after DOM is ready
document.addEventListener("DOMContentLoaded", () => window.HND.init());

// Expose toggleReplyForm globally for onclick handlers
window.toggleReplyForm = function(nodeId) {
  if (window.HND && window.HND.toggleReplyForm) {
    window.HND.toggleReplyForm(nodeId);
  }
};

})(); // Close IIFE


(function () {
// once, even when the file is included twice
if (window.SlashPageExtras) return;
window.SlashPageExtras = true;

// YouTube videos in stories are a picture with a play button (content/datatype/view/ezxmltags/youtube.tpl); the
// player (youtube-nocookie.com) is put in its place only when the reader clicks, so a page with videos loads no
// YouTube scripts until then.
document.addEventListener("click", function (event) {
  var link = event.target.closest ? event.target.closest(".slash-yt .slash-yt-play") : null;
  if (!link) return;
  var box = link.parentNode;
  var id = box.getAttribute("data-yt-id");
  if (!id || !/^[A-Za-z0-9_-]{6,20}$/.test(id)) return;
  event.preventDefault();
  var frame = document.createElement("iframe");
  frame.src = "https://www.youtube-nocookie.com/embed/" + id + "?autoplay=1";
  frame.width = box.getAttribute("data-yt-width") || "560";
  frame.height = box.getAttribute("data-yt-height") || "315";
  frame.title = link.getAttribute("aria-label") || "Video";
  frame.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture";
  frame.allowFullscreen = true;
  box.replaceChildren(frame);
  frame.focus();
});

// Google Analytics (gtag.js) after the page has loaded: the pagelayout prints the configuration script with the
// account in data-bc-ga-id (bcwebsitestatistics); the 180 KB library is fetched once the load event is over, so it
// never holds the page up. Nothing is loaded when no account is set.
window.addEventListener("load", function () {
  var conf = document.querySelector("script[data-bc-ga-id]");
  var id = conf ? conf.getAttribute("data-bc-ga-id") : "";
  if (!id) return;
  setTimeout(function () {
    var s = document.createElement("script");
    s.async = true;
    s.src = "https://www.googletagmanager.com/gtag/js?id=" + encodeURIComponent(id);
    document.head.appendChild(s);
  }, 0);
});
})();
