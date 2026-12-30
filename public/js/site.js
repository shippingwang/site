(function () {
  "use strict";

  /* 触屏：点 book 切换下拉，避免只能悬停 */
  document.querySelectorAll(".nav-book").forEach(function (el) {
    var trigger = el.querySelector(".nav-book__trigger");
    if (!trigger) return;
    trigger.addEventListener("click", function (e) {
      if (window.matchMedia("(hover: hover) and (pointer: fine)").matches) return;
      e.preventDefault();
      var open = el.classList.toggle("is-open");
      trigger.setAttribute("aria-expanded", open ? "true" : "false");
    });
  });
  document.addEventListener("click", function (e) {
    document.querySelectorAll(".nav-book.is-open").forEach(function (el) {
      if (!el.contains(e.target)) el.classList.remove("is-open");
    });
  });

  /* 书架：封面放大 → 淡出 → 进入正文 */
  var entering = false;

  function preferReduceMotion() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  }

  function resetTomeEnter() {
    entering = false;
    document.body.classList.remove("is-tome-entering");
    document.querySelectorAll(".tome-enter").forEach(function (el) {
      el.remove();
    });
  }

  /* 回退时 bfcache 会还原离开前的 DOM；离开前清干净，回来再兜底一次 */
  window.addEventListener("pagehide", resetTomeEnter);
  window.addEventListener("pageshow", resetTomeEnter);

  function enterTome(anchor) {
    var href = anchor.getAttribute("href");
    if (!href || entering) return;

    if (preferReduceMotion()) {
      window.location.href = href;
      return;
    }

    var img = anchor.querySelector(".tome__art img");
    if (!img) {
      window.location.href = href;
      return;
    }

    entering = true;
    var rect = img.getBoundingClientRect();
    var overlay = document.createElement("div");
    overlay.className = "tome-enter";
    overlay.setAttribute("aria-hidden", "true");

    var veil = document.createElement("div");
    veil.className = "tome-enter__veil";

    var cover = document.createElement("div");
    cover.className = "tome-enter__cover";
    cover.style.top = rect.top + "px";
    cover.style.left = rect.left + "px";
    cover.style.width = rect.width + "px";
    cover.style.height = rect.height + "px";

    var clone = img.cloneNode(true);
    clone.removeAttribute("loading");
    cover.appendChild(clone);
    overlay.appendChild(veil);
    overlay.appendChild(cover);
    document.body.appendChild(overlay);
    document.body.classList.add("is-tome-entering");

    /* 适度放大：比卡片大一圈，不到全屏 */
    var maxW = Math.min(window.innerWidth * 0.56, 22 * 16);
    var maxH = window.innerHeight * 0.58;
    var ratio = rect.width / Math.max(rect.height, 1);
    var targetW = maxW;
    var targetH = targetW / ratio;
    if (targetH > maxH) {
      targetH = maxH;
      targetW = targetH * ratio;
    }
    var targetLeft = (window.innerWidth - targetW) / 2;
    var targetTop = (window.innerHeight - targetH) / 2;

    var done = false;
    function go() {
      if (done) return;
      done = true;
      /* 遮罩留给 pagehide 清；跳转前若清掉会闪回书架 */
      window.location.href = href;
    }

    function startFade() {
      overlay.classList.add("is-fade");
      window.setTimeout(go, 420);
    }

    requestAnimationFrame(function () {
      overlay.classList.add("is-on");
      requestAnimationFrame(function () {
        overlay.classList.add("is-expand");
        cover.style.top = targetTop + "px";
        cover.style.left = targetLeft + "px";
        cover.style.width = targetW + "px";
        cover.style.height = targetH + "px";
      });
    });

    cover.addEventListener("transitionend", function onEnd(e) {
      if (e.propertyName !== "width" && e.propertyName !== "transform") return;
      cover.removeEventListener("transitionend", onEnd);
      startFade();
    });
    window.setTimeout(function () {
      if (!overlay.classList.contains("is-fade")) startFade();
    }, 720);
  }

  document.querySelectorAll("a.tome[data-tome-enter]").forEach(function (anchor) {
    anchor.addEventListener("click", function (e) {
      if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      if (e.button !== 0) return;
      e.preventDefault();
      enterTome(anchor);
    });
  });

  var nodes = document.querySelectorAll(".reveal");
  if (!nodes.length || !("IntersectionObserver" in window)) {
    nodes.forEach(function (el) {
      el.classList.add("is-in");
    });
    return;
  }

  var io = new IntersectionObserver(
    function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-in");
        io.unobserve(entry.target);
      });
    },
    { threshold: 0.12, rootMargin: "0px 0px -8% 0px" }
  );

  nodes.forEach(function (el, i) {
    el.style.transitionDelay = Math.min(i * 60, 240) + "ms";
    io.observe(el);
  });
})();
