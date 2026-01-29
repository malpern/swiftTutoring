/**
 * Tutorial Interactivity
 * - Dark mode toggle with localStorage persistence
 * - Code copy functionality
 * - Section text copy
 * - Before/after comparison slider
 * - Code-explanation hover highlighting
 */

(function() {
  'use strict';

  // ===== DARK MODE =====
  function initDarkMode() {
    const toggle = document.querySelector('.theme-toggle');
    if (!toggle) return;

    // Check saved preference or system preference
    const savedTheme = localStorage.getItem('theme');
    const systemDark = window.matchMedia('(prefers-color-scheme: dark)').matches;

    if (savedTheme === 'dark' || (!savedTheme && systemDark)) {
      document.documentElement.setAttribute('data-theme', 'dark');
    }

    toggle.addEventListener('click', () => {
      const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
      const newTheme = isDark ? 'light' : 'dark';

      document.documentElement.setAttribute('data-theme', newTheme);
      localStorage.setItem('theme', newTheme);
    });

    // Listen for system theme changes
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (e) => {
      if (!localStorage.getItem('theme')) {
        document.documentElement.setAttribute('data-theme', e.matches ? 'dark' : 'light');
      }
    });
  }

  // ===== CODE COPY =====
  function initCodeCopy() {
    document.querySelectorAll('.copy-btn').forEach(button => {
      button.addEventListener('click', () => {
        const codeBlock = button.closest('.code-block');
        if (!codeBlock) return;

        const code = codeBlock.querySelector('pre').innerText;
        navigator.clipboard.writeText(code).then(() => {
          const originalText = button.innerText;
          button.innerText = 'Copied!';
          setTimeout(() => {
            button.innerText = originalText;
          }, 2000);
        });
      });
    });
  }

  // ===== SECTION COPY =====
  function initSectionCopy() {
    document.querySelectorAll('.section-copy-btn').forEach(button => {
      button.addEventListener('click', () => {
        const section = button.closest('section');
        if (!section) return;

        const clone = section.cloneNode(true);

        // Remove elements we don't want to copy
        clone.querySelectorAll('.code-block, .diagram-container, .json-block, .xcode-nav, .callout-instructor, .section-copy-btn, .step-number, .comparison, .comparison-slider').forEach(el => el.remove());

        let text = clone.innerText
          .replace(/\n{3,}/g, '\n\n')
          .replace(/Copy\n?/g, '')
          .trim();

        navigator.clipboard.writeText(text).then(() => {
          button.classList.add('copied');
          const originalHTML = button.innerHTML;
          button.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg> Copied!';
          setTimeout(() => {
            button.classList.remove('copied');
            button.innerHTML = originalHTML;
          }, 2000);
        });
      });
    });
  }

  // ===== COMPARISON SLIDER =====
  function initComparisonSliders() {
    document.querySelectorAll('.comparison-slider').forEach(slider => {
      const handle = slider.querySelector('.slider-handle');
      const beforePanel = slider.querySelector('.before-panel');
      if (!handle || !beforePanel) return;

      let isDragging = false;

      function updatePosition(clientX) {
        const rect = slider.getBoundingClientRect();
        let x = clientX - rect.left;
        x = Math.max(40, Math.min(x, rect.width - 40));
        const percent = (x / rect.width) * 100;

        beforePanel.style.width = percent + '%';
        handle.style.left = percent + '%';
      }

      handle.addEventListener('mousedown', (e) => {
        isDragging = true;
        e.preventDefault();
      });

      document.addEventListener('mousemove', (e) => {
        if (!isDragging) return;
        updatePosition(e.clientX);
      });

      document.addEventListener('mouseup', () => {
        isDragging = false;
      });

      // Touch support
      handle.addEventListener('touchstart', (e) => {
        isDragging = true;
        e.preventDefault();
      });

      document.addEventListener('touchmove', (e) => {
        if (!isDragging) return;
        updatePosition(e.touches[0].clientX);
      });

      document.addEventListener('touchend', () => {
        isDragging = false;
      });

      // Initialize at 50%
      beforePanel.style.width = '50%';
      handle.style.left = '50%';
    });
  }

  // ===== CODE-EXPLANATION LINKING =====
  function initCodeHighlighting() {
    // Find elements with data-highlight attribute
    document.querySelectorAll('[data-highlight]').forEach(element => {
      const targetLines = element.getAttribute('data-highlight').split(',').map(s => s.trim());

      element.addEventListener('mouseenter', () => {
        // Find the nearest code block
        const section = element.closest('section');
        if (!section) return;

        const codeBlock = section.querySelector('.code-block');
        if (!codeBlock) return;

        const lines = codeBlock.querySelectorAll('.line');
        targetLines.forEach(lineSpec => {
          if (lineSpec.includes('-')) {
            // Range: "5-10"
            const [start, end] = lineSpec.split('-').map(Number);
            for (let i = start - 1; i < end && i < lines.length; i++) {
              if (lines[i]) lines[i].classList.add('highlight-pulse');
            }
          } else {
            // Single line
            const lineNum = parseInt(lineSpec, 10) - 1;
            if (lines[lineNum]) lines[lineNum].classList.add('highlight-pulse');
          }
        });
      });

      element.addEventListener('mouseleave', () => {
        document.querySelectorAll('.line.highlight-pulse').forEach(line => {
          line.classList.remove('highlight-pulse');
        });
      });
    });
  }

  // ===== SVG ANIMATION TRIGGERS =====
  function initDiagramAnimations() {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('animate');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.3 });

    document.querySelectorAll('.diagram-container').forEach(diagram => {
      observer.observe(diagram);
    });
  }

  // ===== INITIALIZE =====
  function init() {
    initDarkMode();
    initCodeCopy();
    initSectionCopy();
    initComparisonSliders();
    initCodeHighlighting();
    initDiagramAnimations();
  }

  // Run when DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
