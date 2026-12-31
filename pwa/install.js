(() => {
  const button = document.querySelector("#install-app");
  const status = document.querySelector("#install-help");
  const manifestLink = document.querySelector('link[rel="manifest"]');
  if ("serviceWorker" in navigator && manifestLink) {
    const appRoot = new URL("./", manifestLink.href);
    // Do not reload an active Godot session. A new game uses the new cache.
    navigator.serviceWorker.addEventListener("controllerchange", async () => {
      if (!button) return;
      try {
        const release = await (await fetch(new URL("version.json", appRoot), {cache:"no-store"})).json();
        if (release.build !== document.querySelector('meta[name="lg404-build"]')?.content) location.reload();
      } catch { /* Offline: keep the current portal. */ }
    });
    // On a first launch, reuse the in-flight atomic precache instead of
    // racing a second WASM/PCK download. Never block an existing session.
    let registrationFailed = false;
    const play = document.querySelector('a[href="premium/"]');
    if (play && status) {
      let opening = false;
      play.addEventListener("click", async event => {
        if (event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey ||
            event.altKey || registrationFailed || navigator.serviceWorker.controller || !navigator.onLine) return;
        event.preventDefault();
        if (opening) return;
        opening = true;
        status.hidden = false;
        status.textContent = "Preparando el juego (unos 53 MB la primera vez). Después podrás jugar desde la caché.";
        const destination = play.href;
        let timer;
        try {
          await Promise.race([
            registrationAttempt.then(registration => registration ? navigator.serviceWorker.ready : undefined),
            new Promise(resolve => { timer = setTimeout(resolve, 35000); })
          ]);
        } finally {
          clearTimeout(timer);
          location.assign(destination);
        }
      });
    }
    const registrationAttempt = navigator.serviceWorker.register(new URL("sw.js", appRoot), {scope: appRoot.href, updateViaCache: "none"})
      .then(registration => {
        if (registration.active) registration.update().catch(() => {});
        window.addEventListener("online", () => registration.update().catch(() => {}));
        return registration;
      })
      .catch(() => {
        registrationFailed = true;
        if (status) {
          status.hidden = false;
          status.textContent = "La instalación sigue disponible; la caché sin conexión no pudo activarse.";
        }
      });
  }
  if (!button || !status) return;

  let installPrompt = null;
  const ios = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
    (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
  const installed = window.matchMedia("(display-mode: standalone)").matches ||
    navigator.standalone === true;

  button.hidden = installed;
  if (installed) return;

  window.addEventListener("beforeinstallprompt", event => {
    event.preventDefault();
    installPrompt = event;
    button.hidden = false;
  });

  window.addEventListener("appinstalled", () => {
    installPrompt = null;
    button.hidden = true;
    status.hidden = false;
    status.textContent = "La aplicación quedó instalada.";
  });

  button.addEventListener("click", async () => {
    status.hidden = false;
    if (installPrompt) {
      installPrompt.prompt();
      const choice = await installPrompt.userChoice;
      status.textContent = choice.outcome === "accepted"
        ? "Instalación iniciada."
        : "Puedes instalarla más tarde desde el menú del navegador.";
      installPrompt = null;
    } else if (ios) {
      status.textContent = "En Safari: Compartir → Añadir a pantalla de inicio.";
    } else {
      status.textContent = "Abre el menú del navegador y elige «Instalar aplicación» o «Añadir a pantalla de inicio».";
    }
  });
})();
