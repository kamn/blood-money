for (const list of document.querySelectorAll("[role=tablist]")) {
  const tabs = [...list.children];
  const show = tab => {
    for (const t of tabs) {
      const on = t === tab;
      t.setAttribute("aria-selected", on);
      t.tabIndex = on ? 0 : -1;
      document.getElementById(t.getAttribute("aria-controls")).hidden = !on;
    }
  };
  list.onclick = e => tabs.includes(e.target) && show(e.target);
  list.onkeydown = e => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
    if (!step) return;
    const next = tabs[(tabs.indexOf(e.target) + step + tabs.length) % tabs.length];
    show(next);
    next.focus();
  };
}
for (const b of document.querySelectorAll("[data-copy]")) {
  const label = b.querySelector(".copy");
  b.onclick = async () => {
    try {
      await navigator.clipboard.writeText(b.dataset.copy);
      label.textContent = "copied";
    } catch {
      label.textContent = "select it";
    }
    setTimeout(() => (label.textContent = "copy"), 1500);
  };
}
