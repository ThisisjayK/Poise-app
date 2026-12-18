// Poise launch site: scroll reveals and a few small animations.
// The page reads fine without this file; it only adds motion.
(function () {
  window.__poise = true;
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var root = document.documentElement;

  // Get the code: one copyable setup line per coding agent.
  var gc = document.querySelector('.getcode');
  if (gc) {
    var repo = gc.getAttribute('data-repo') + '.git';
    var prompt = 'Clone ' + repo + ' into a folder named poise, then set up Poise by following poise/SETUP_WITH_AI.md.';
    var agents = {
      claude: ['Paste in Terminal', 'git clone ' + repo + ' poise && cd poise && claude "set up Poise"'],
      codex: ['Paste in Terminal', 'git clone ' + repo + ' poise && cd poise && codex "set up Poise"'],
      antigravity: ['Paste into the Antigravity agent chat', prompt],
      cursor: ['Paste into Cursor’s agent chat', prompt],
      other: ['Paste into your coding agent', prompt]
    };
    var hint = gc.querySelector('.gc-hint'), code = gc.querySelector('.gc-code code'), copy = gc.querySelector('.gc-copy');
    gc.querySelectorAll('.gc-tabs button').forEach(function (b) {
      b.addEventListener('click', function () {
        gc.querySelectorAll('.gc-tabs button').forEach(function (o) { o.setAttribute('aria-pressed', String(o === b)); });
        var a = agents[b.getAttribute('data-agent')];
        hint.textContent = a[0]; code.textContent = a[1]; copy.textContent = 'Copy';
      });
    });
    copy.addEventListener('click', function () {
      var text = code.textContent;
      var done = function () { copy.textContent = 'Copied'; setTimeout(function () { copy.textContent = 'Copy'; }, 1800); };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(done, function () { fallback(text); done(); });
      } else { fallback(text); done(); }
    });
    function fallback(text) {
      var t = document.createElement('textarea');
      t.value = text; t.setAttribute('readonly', ''); t.style.position = 'fixed'; t.style.opacity = '0';
      document.body.appendChild(t); t.select();
      try { document.execCommand('copy'); } catch (e) {}
      t.remove();
    }
  }

  // Stagger groups of siblings that reveal together.
  document.querySelectorAll('.steps, .split, .facts, .setup-steps, .faq').forEach(function (group) {
    group.querySelectorAll('.reveal').forEach(function (el, i) {
      el.style.setProperty('--d', (i * 0.09) + 's');
    });
  });
  document.querySelectorAll('.hero-copy .reveal').forEach(function (el, i) {
    el.style.setProperty('--d', (i * 0.12) + 's');
  });

  // Voice wave: a port of VoiceWaveView in the app (AppleDesignSystem.swift).
  // Three strands (ink, accent blue, grey) under a Gaussian envelope whose center
  // drifts, over a base line that fades out at both ends.
  var SVGNS = 'http://www.w3.org/2000/svg';
  var voices = Array.prototype.slice.call(document.querySelectorAll('.voice'));
  voices.forEach(function (svg, n) {
    var dark = svg.classList.contains('voice-dark');
    var ink = dark ? '#E6EAF0' : '#121317';
    var id = 'vfade' + n;
    var vb = svg.viewBox.baseVal;
    svg.innerHTML =
      '<defs><linearGradient id="' + id + '" x1="0" x2="1" y1="0" y2="0">' +
      '<stop offset="0" stop-color="' + ink + '" stop-opacity="0"/>' +
      '<stop offset=".5" stop-color="' + ink + '" stop-opacity=".35"/>' +
      '<stop offset="1" stop-color="' + ink + '" stop-opacity="0"/></linearGradient></defs>' +
      '<path d="M0 ' + vb.height / 2 + ' H' + vb.width + '" stroke="url(#' + id + ')" style="stroke-width:1"/>' +
      '<path stroke="#45474D" opacity=".9"/><path stroke="#3279F9" opacity=".9"/><path stroke="' + ink + '" opacity=".9"/>';
  });
  var strands = [ // drawn back to front: grey, accent, ink
    { phase: 0.9, scale: 0.7 }, { phase: 0.45, scale: 0.85 }, { phase: 0.0, scale: 1.0 }
  ];
  var drawVoice = function (svg, ms) {
    var t = ms / 1000;
    var vb = svg.viewBox.baseVal;
    var w = vb.width, h = vb.height, mid = h / 2;
    // Simulated speech loudness, since there is no microphone here.
    var level = Math.max(0, 0.32 + 0.28 * Math.sin(t * 1.7) * Math.sin(t * 0.83 + 1) + 0.08 * Math.sin(t * 5.3));
    var loud = Math.min(1, level * 1.8);
    var amp = (0.06 + 0.94 * loud) * h * 0.44;
    var center = 0.5 + 0.26 * Math.sin(t * 0.6);
    var paths = svg.querySelectorAll('path');
    strands.forEach(function (st, k) {
      var d = '';
      for (var x = 0; x <= w; x += 4) {
        var nx = x / w;
        var env = Math.exp(-Math.pow((nx - center) / 0.2, 2)) + 0.45 * Math.exp(-Math.pow((nx - (1 - center)) / 0.14, 2));
        var y = mid - amp * st.scale * env * Math.sin(nx * 9 * Math.PI + t * 3.2 + st.phase);
        d += (x ? ' L' : 'M') + x + ' ' + y.toFixed(2);
      }
      paths[k + 1].setAttribute('d', d);
    });
  };

  // Split text into words so it can be revealed word by word (like WordRevealText).
  var splitWords = function (el) {
    var words = el.textContent.trim().split(/\s+/);
    el.innerHTML = words.map(function (w, i) { return '<span class="w" style="--i:' + i + '">' + w + '</span>'; }).join(' ');
    return el.querySelectorAll('.w');
  };
  document.querySelectorAll('.reveal-words').forEach(splitWords);

  if (reduce || !('IntersectionObserver' in window)) {
    document.querySelectorAll('.reveal').forEach(function (el) { el.classList.add('in'); });
    document.querySelectorAll('.term').forEach(function (el) { el.classList.add('in'); });
    voices.forEach(function (v) { drawVoice(v, 1200); });
    return;
  }

  // Product scene: as you scroll, the laptop opens, the call starts,
  // the question is typed and the cue builds line by line.
  root.classList.add('motion');
  var scene = document.querySelector('.scene');
  if (scene) {
    var hud = scene.querySelector('.scene-hud');
    var liveText = hud.querySelector('.ph-live-text');
    var question = hud.querySelector('.ph-q').textContent;
    var ansWords = splitWords(hud.querySelector('.ph-ans'));
    var steps = scene.querySelectorAll('.scene-steps li');
    var clamp = function (v) { return Math.max(0, Math.min(1, v)); };
    var seg = function (p, a, b) { return clamp((p - a) / (b - a)); };
    var ease = function (t) { return 1 - Math.pow(1 - t, 3); };
    var sceneTick = false;
    var renderScene = function () {
      sceneTick = false;
      var r = scene.getBoundingClientRect();
      var total = r.height - window.innerHeight;
      var p = total > 0 ? clamp(-r.top / total) : 1;
      var open = ease(seg(p, 0, 0.28));
      scene.style.setProperty('--lid', (-88 * (1 - open)).toFixed(2) + 'deg');
      scene.style.setProperty('--scale', (0.82 + 0.18 * open).toFixed(3));
      scene.style.setProperty('--content', ease(seg(p, 0.2, 0.32)).toFixed(3));
      scene.style.setProperty('--call', ease(seg(p, 0.27, 0.38)).toFixed(3));
      scene.style.setProperty('--hud', ease(seg(p, 0.38, 0.44)).toFixed(3));
      // The interviewer speaks: the live THEM line types out.
      var typed = Math.round(seg(p, 0.45, 0.58) * question.length);
      liveText.textContent = 'THEM: ' + question.slice(0, typed);
      scene.style.setProperty('--live', (p > 0.45 && p < 0.66 ? 1 : 0));
      // The question lands, Poise names the story, the answer streams in.
      hud.classList.toggle('turn', p >= 0.58);
      hud.classList.toggle('note', p >= 0.62);
      var shown = Math.round(seg(p, 0.64, 0.92) * ansWords.length);
      for (var i = 0; i < ansWords.length; i++) ansWords[i].classList.toggle('on', i < shown);
      var step = p < 0.42 ? 0 : (p < 0.6 ? 1 : 2);
      for (var j = 0; j < steps.length; j++) steps[j].classList.toggle('on', j === step);
    };
    window.addEventListener('scroll', function () {
      if (!sceneTick) { sceneTick = true; requestAnimationFrame(renderScene); }
    }, { passive: true });
    window.addEventListener('resize', renderScene);
    renderScene();
  }

  // Features gallery: pin the section and turn vertical scrolling into sideways
  // movement, one pixel for one pixel, then let the page scroll on after the last card.
  // Only on wide screens tall enough to show the whole section; elsewhere it swipes.
  var pinSection = document.getElementById('features');
  var pinTrack = pinSection && pinSection.querySelector('.hl-track');
  var pinSticky = pinSection && pinSection.querySelector('.hl-sticky');
  if (pinTrack && pinSticky) {
    var NAV = 48, pinMax = 0;
    var pinScroll = function () {
      if (!pinMax) return;
      var p = Math.max(0, Math.min(1, (NAV - pinSection.getBoundingClientRect().top) / pinMax));
      pinTrack.scrollLeft = p * pinMax;
    };
    var pinSetup = function () {
      pinSection.classList.add('hl-pin');
      pinSection.style.height = '';
      var avail = window.innerHeight - NAV;
      var fits = window.innerWidth > 760 && pinSticky.scrollHeight <= avail;
      pinMax = fits ? pinTrack.scrollWidth - pinTrack.clientWidth : 0;
      if (pinMax > 0) {
        pinSection.style.height = (avail + pinMax) + 'px';
        pinScroll();
      } else {
        pinMax = 0;
        pinSection.classList.remove('hl-pin');
      }
    };
    window.addEventListener('scroll', function () { requestAnimationFrame(pinScroll); }, { passive: true });
    window.addEventListener('resize', pinSetup);
    pinSetup();
  }

  // Fade and slide sections in as they scroll into view.
  var revealer = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting) {
        e.target.classList.add('in');
        revealer.unobserve(e.target);
      }
    });
  }, { rootMargin: '0px 0px -8% 0px', threshold: 0.12 });
  document.querySelectorAll('.reveal').forEach(function (el) { revealer.observe(el); });

  // Run looping animations only while they're on screen.
  var player = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) { e.target.classList.toggle('play', e.isIntersecting); });
  }, { threshold: 0.2 });
  document.querySelectorAll('.hl-card').forEach(function (el) { player.observe(el); });

  // Light up the statement word by word as it scrolls past.
  var lit = document.querySelector('[data-lit]');
  if (lit) {
    var words = lit.textContent.trim().split(/\s+/);
    lit.innerHTML = words.map(function (w) { return '<span class="w">' + w + '</span>'; }).join(' ');
    var spans = lit.querySelectorAll('.w');
    var ticking = false;
    var update = function () {
      ticking = false;
      var r = lit.getBoundingClientRect();
      var vh = window.innerHeight;
      // 0 when the block's top reaches 85% of the viewport, 1 when its bottom reaches 45%.
      var start = vh * 0.85, end = vh * 0.45;
      var p = (start - r.top) / ((start - end) + r.height);
      p = Math.max(0, Math.min(1, p));
      var n = Math.round(p * spans.length);
      for (var i = 0; i < spans.length; i++) spans[i].classList.toggle('on', i < n);
    };
    window.addEventListener('scroll', function () {
      if (!ticking) { ticking = true; requestAnimationFrame(update); }
    }, { passive: true });
    window.addEventListener('resize', update);
    update();
  }

  // Terminal lines appear once the setup card is in view.
  var termObs = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (e.isIntersecting) { e.target.classList.add('in'); termObs.unobserve(e.target); }
    });
  }, { threshold: 0.4 });
  document.querySelectorAll('.term').forEach(function (el) { termObs.observe(el); });

  // Animate each voice line only while it's on screen.
  voices.forEach(function (v) {
    var raf = 0;
    var loop = function (t) { drawVoice(v, t); raf = requestAnimationFrame(loop); };
    new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (e.isIntersecting && !raf) raf = requestAnimationFrame(loop);
        if (!e.isIntersecting && raf) { cancelAnimationFrame(raf); raf = 0; }
      });
    }).observe(v);
  });

  root.classList.add('ready');
})();
