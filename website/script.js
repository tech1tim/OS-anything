/* OS-anything · Realme UI 7 inspired interactions
   - Sticky header shadow on scroll
   - Scroll-reveal for .reveal elements
   - Ripple on .button when clicked
   - Footer year
   Honors prefers-reduced-motion.
*/
(() => {
  "use strict";

  const prefersReduced =
    window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* Footer year */
  const year = document.getElementById("year");
  if (year) year.textContent = String(new Date().getFullYear());

  /* Sticky header shadow when scrolled */
  const header = document.getElementById("siteHeader");
  if (header) {
    const onScroll = () => {
      if (window.scrollY > 8) header.classList.add("is-scrolled");
      else header.classList.remove("is-scrolled");
    };
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
  }

  if (prefersReduced) {
    /* Still show everything, just skip motion */
    document.querySelectorAll(".reveal").forEach((el) => el.classList.add("is-visible"));
    return;
  }

  /* Scroll-reveal using IntersectionObserver */
  const reveals = Array.from(document.querySelectorAll(".reveal"));
  if ("IntersectionObserver" in window && reveals.length) {
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            io.unobserve(entry.target);
          }
        });
      },
      { root: null, rootMargin: "0px 0px -10% 0px", threshold: 0.08 }
    );
    reveals.forEach((el) => io.observe(el));
  } else {
    reveals.forEach((el) => el.classList.add("is-visible"));
  }

  /* Ripple on .button — Realme UI 7 style */
  const buttons = Array.from(document.querySelectorAll(".button"));
  buttons.forEach((btn) => {
    btn.addEventListener("pointerdown", (ev) => {
      const rect = btn.getBoundingClientRect();
      const x = ((ev.clientX - rect.left) / rect.width) * 100;
      const y = ((ev.clientY - rect.top) / rect.height) * 100;
      btn.style.setProperty("--ripple-x", x + "%");
      btn.style.setProperty("--ripple-y", y + "%");
      btn.classList.remove("is-rippling");
      /* restart animation */
      void btn.offsetWidth;
      btn.classList.add("is-rippling");
      window.setTimeout(() => btn.classList.remove("is-rippling"), 480);
    });
  });

  /* Subtle parallax on the hero desktop-scene blobs */
  const scene = document.querySelector(".desktop-scene");
  if (scene) {
    const blobs = Array.from(scene.querySelectorAll(".blob"));
    scene.addEventListener("pointermove", (ev) => {
      const rect = scene.getBoundingClientRect();
      const cx = (ev.clientX - rect.left) / rect.width - 0.5;
      const cy = (ev.clientY - rect.top) / rect.height - 0.5;
      blobs.forEach((b, i) => {
        const depth = (i + 1) * 8;
        b.style.transform = `translate(${cx * depth}px, ${cy * depth}px)`;
      });
    });
    scene.addEventListener("pointerleave", () => {
      blobs.forEach((b) => (b.style.transform = ""));
    });
  }
})();
