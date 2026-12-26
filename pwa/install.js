(() => {
  const button = document.querySelector("#install-app");
  const status = document.querySelector("#install-help");
  const manifestLink = document.querySelector('link[rel="manifest"]');
  if ("serviceWorker" in navigator && manifestLink) {
    const appRoot = new URL("./", manifestLink.href);
    navigator.serviceWorker.register(new URL("sw.js", appRoot), {scope: appRoot.href})
      .catch(() => {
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
