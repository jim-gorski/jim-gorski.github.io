(function() {
  'use strict';

  document.documentElement.classList.add('js-enabled');

  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  requestAnimationFrame(function() {
    document.body.classList.add('is-ready');
  });

  var sidebar = document.getElementById('sidebar');
  var openButton = document.getElementById('btn-open-sidebar');

  if (!sidebar || !openButton) {
    return;
  }

  var affected = Array.prototype.slice.call(document.querySelectorAll(
    '#header, #main, .post-header-cover, .post, .header-title, .header-right-picture'
  ));

  function setOpen(open) {
    sidebar.classList.toggle('pushed', open);
    affected.forEach(function(element) {
      element.classList.toggle('pushed', open);
    });
    document.body.style.overflowX = open ? 'hidden' : '';
    openButton.setAttribute('aria-expanded', open ? 'true' : 'false');
  }

  openButton.setAttribute('aria-expanded', 'false');
  openButton.addEventListener('click', function(event) {
    event.preventDefault();
    setOpen(true);
  });

  document.addEventListener('click', function(event) {
    if (!sidebar.classList.contains('pushed')) {
      return;
    }
    if (sidebar.contains(event.target) || openButton.contains(event.target)) {
      return;
    }
    setOpen(false);
  });

  document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
      setOpen(false);
      if (window.location.hash === '#about') {
        history.replaceState(null, '', window.location.pathname + window.location.search);
      }
    }
  });

  window.addEventListener('resize', function() {
    if (window.innerWidth > 768) {
      setOpen(false);
    }
  });

  document.addEventListener('click', function(event) {
    var link = event.target.closest('a');
    if (!link || event.defaultPrevented || event.button !== 0 ||
        event.metaKey || event.ctrlKey || event.shiftKey || event.altKey ||
        link.target || link.hasAttribute('download')) {
      return;
    }

    var destination = new URL(link.href, window.location.href);
    if (destination.origin !== window.location.origin ||
        destination.pathname === window.location.pathname && destination.hash) {
      return;
    }

    if (reduceMotion) {
      return;
    }

    event.preventDefault();
    document.body.classList.add('is-leaving');
    window.setTimeout(function() {
      window.location.assign(destination.href);
    }, 130);
  });
})();
