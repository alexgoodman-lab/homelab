// Health line, storage bars, temperature colour, and a dimmer Pixel display at night
(function () {
  const NIGHT_START = 23, NIGHT_END = 7;        // the Pixel dims between these hours
  const DISK_WARN = 75, DISK_BAD = 90;          // percent full
  const TEMP_WARN = 85, TEMP_BAD = 95;          // CPU package, in Celsius

  const units = { B: 1, kB: 1e3, KB: 1e3, MB: 1e6, GB: 1e9, TB: 1e12 };
  const colour = { ok: "var(--ok)", warn: "var(--warn)", bad: "var(--bad)" };
  const card = (name) => document.querySelector(`[data-name="${name}"]`);
  const grade = (value, warn, bad) => (value > bad ? "bad" : value > warn ? "warn" : "ok");
  const size = (text) => {
    const m = (text || "").replace(/,/g, "").match(/([\d.]+)\s*([kKMGT]?B)/);
    return m ? parseFloat(m[1]) * units[m[2]] : NaN;
  };

  // Each check returns ok, warn, bad, or null while it has no data yet
  function disk(name) {
    const el = card(name);
    if (!el) return null;
    const values = [...el.querySelectorAll(".service-block-value")].map((v) => size(v.textContent));
    const used = (values[0] / values[values.length - 1]) * 100;
    if (!Number.isFinite(used)) return null;
    const level = grade(used, DISK_WARN, DISK_BAD);
    el.style.setProperty("--used", used.toFixed(1));
    el.style.setProperty("--bar", colour[level]);
    return level;
  }
  function temperature() {
    const el = card("Temperature");
    const m = el && el.textContent.match(/(\d+(?:\.\d+)?)\s*°?\s*C\b/);
    if (!m) return null;
    const level = grade(parseFloat(m[1]), TEMP_WARN, TEMP_BAD);
    el.dataset.level = level;
    return level;
  }
  function service(name) {
    const el = card(name);
    if (!el) return null;
    if (/API Error/i.test(el.textContent)) return "bad";
    if (el.querySelector('[data-highlight-level="danger"]')) return "bad";
    if (el.querySelector('[data-highlight-level="warn"]')) return "warn";
    const values = [...el.querySelectorAll(".service-block-value")].map((v) => v.textContent.trim());
    return values.length && !values.includes("-") ? "ok" : null;
  }

  function update() {
    const checks = {
      "Proxmox": service("Proxmox"), "Pi-hole": service("Pi-hole"),
      "Uptime Kuma": service("Uptime Kuma"), "Healthchecks": service("Healthchecks"),
      "8 TB drive": disk("8 TB Drive"), "SSD": disk("SSD"), "Temperature": temperature(),
      "Container backups": service("Containers"),
      "Immich database": service("Immich DB"),
      "Photo backups": service("Photos"),
      "Drive health": service("Drive health"),
    };
    const names = (level) => Object.keys(checks).filter((k) => checks[k] === level);
    const bad = names("bad"), warn = names("warn"), waiting = names(null);
    let level = "ok", text = "All checks passing";
    if (bad.length) { level = "bad"; text = bad.length > 1 ? `${bad.length} problems` : `Check ${bad[0]}`; }
    else if (waiting.length) { level = "wait"; text = waiting.length > 1 ? "Checking" : `No data: ${waiting[0]}`; }
    else if (warn.length) { level = "warn"; text = warn.length > 1 ? `${warn.length} warnings` : `Watch ${warn[0]}`; }

    const header = document.querySelector("#widgets-wrap > :first-child");
    if (header) { header.dataset.health = text; header.dataset.level = level; }

    const hour = new Date().getHours();
    document.body.classList.toggle("night", hour >= NIGHT_START || hour < NIGHT_END);
  }
  setInterval(update, 3000);
})();

// keep cards fresh: most only update when the page gets focus, which never happens on the Pixel
setInterval(() => window.dispatchEvent(new Event("focus")), 60000);
