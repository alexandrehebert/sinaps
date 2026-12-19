// Only offer a browser-provided install action, or Apple's manual Share steps.
const install = document.getElementById('install');
const help = document.getElementById('install-help');
const standalone = matchMedia('(display-mode: standalone), (display-mode: fullscreen)');
const apple = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
  (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
let invitation;
let installed = false;

function updateInstall() {
  const labels = catalogs[document.documentElement.lang.replace('-', '_')] || catalogs.en;
  install.hidden = installed || standalone.matches || navigator.standalone ||
    !(invitation || (apple && window.isSecureContext && help.showModal));
  install.querySelector('span').textContent = labels.Install;
  install.title = labels.Install + ' SINAPS';
  install.setAttribute('aria-label', install.title);
  help.querySelector('h2').textContent = install.title;
  help.querySelector('p').textContent = labels['Tap Share, then Add to Home Screen.'];
  help.querySelector('button').textContent = labels.Back;
}
new MutationObserver(updateInstall).observe(document.documentElement, {attributeFilter:['lang']});
standalone.addEventListener('change', updateInstall);
addEventListener('beforeinstallprompt', event => {
  event.preventDefault();
  invitation = event;
  updateInstall();
});
addEventListener('appinstalled', () => {
  installed = true;
  invitation = null;
  updateInstall();
});
install.addEventListener('click', async () => {
  if (!invitation) {
    if (apple) help.showModal();
    return;
  }
  const prompt = invitation;
  invitation = null;
  updateInstall();
  try {
    await prompt.prompt();
  } catch (error) {
    console.warn('Install prompt unavailable', error);
  } finally {
    canvas.focus();
  }
});
help.addEventListener('close', () => canvas.focus());
help.addEventListener('keydown', event => event.stopPropagation());
updateInstall();
