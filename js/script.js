/**
 * Small interactive behaviors for the CI/CD demo site.
 * - Mobile navigation toggle
 * - Smooth in-page anchor handling (fallback-friendly)
 * - Dynamic "last updated" label based on document metadata
 */
(function () {
  "use strict";

  // Mobile nav toggle
  var toggle = document.getElementById("navToggle");
  var navLinks = document.getElementById("navLinks");

  if (toggle && navLinks) {
    toggle.addEventListener("click", function () {
      var isOpen = navLinks.classList.toggle("open");
      toggle.setAttribute("aria-expanded", String(isOpen));
      toggle.setAttribute("aria-label", isOpen ? "Close menu" : "Open menu");
    });

    // Close menu when a nav link is clicked (mobile)
    navLinks.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () {
        navLinks.classList.remove("open");
        toggle.setAttribute("aria-expanded", "false");
        toggle.setAttribute("aria-label", "Open menu");
      });
    });
  }

  // Show the document's last modified date in a friendly format
  var lastUpdated = document.getElementById("last-updated");
  if (lastUpdated) {
    var modified = new Date(document.lastModified);
    if (!isNaN(modified.getTime())) {
      var formatted = modified.toLocaleDateString("en-US", {
        year: "numeric",
        month: "long",
        day: "numeric"
      });
      // Only override if the page was actually served/modified (not the placeholder)
      // Keep the static value as a reliable fallback for file:// viewing.
      if (document.lastModified && document.lastModified !== "") {
        lastUpdated.textContent = formatted;
      }
    }
  }

  // Small console signature for verification
  console.log("CI/CD Netlify Project loaded. Version: v1.0.3");
})();
