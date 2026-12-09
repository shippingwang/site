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
