import type { FoodBiome, ReuseManifest } from '../assets/contracts.ts';

function element<T extends HTMLElement>(id: string, expected: new () => T): T {
  const result = document.getElementById(id);
  if (!(result instanceof expected)) throw new Error(`Élément d’interface absent : ${id}`);
  return result;
}

export function setLoadStatus(message: string): void {
  element('load-status', HTMLParagraphElement).textContent = message;
}

export function showError(error: unknown): void {
  const box = element('error', HTMLDivElement);
  box.textContent = `L’atelier n’a pas pu démarrer. ${error instanceof Error ? error.message : String(error)} Rechargez la page après correction.`;
  box.hidden = false;
  setLoadStatus('Chargement interrompu.');
  for (const id of ['biome', 'pause', 'pose']) {
    const control = document.getElementById(id);
    if (control instanceof HTMLButtonElement || control instanceof HTMLSelectElement) control.disabled = true;
  }
}

export function connectReviewUi(
  manifest: ReuseManifest,
  selectBiome: (biome: FoodBiome) => void,
  togglePause: () => boolean,
  togglePose: () => boolean,
): { readonly updatePause: (paused: boolean) => void; readonly dispose: () => void } {
  const biome = element('biome', HTMLSelectElement);
  const pause = element('pause', HTMLButtonElement);
  const pose = element('pose', HTMLButtonElement);
  const foodList = element('food-list', HTMLUListElement);
  biome.replaceChildren(...manifest.foodBiomes.map((item) => new Option(item.name, item.id)));
  biome.value = manifest.foodBiomes.some((item) => item.id === 'twilight_forest') ? 'twilight_forest' : (manifest.foodBiomes[0]?.id ?? '');
  const updatePause = (paused: boolean): void => {
    pause.textContent = paused ? 'Reprendre' : 'Pause';
    pause.setAttribute('aria-pressed', String(paused));
  };
  const select = (): void => {
    const selected = manifest.foodBiomes.find((item) => item.id === biome.value);
    if (!selected) return;
    selectBiome(selected);
    const texture = manifest.textures.find((item) => item.key === selected.textureKey);
    if (!texture) return;
    foodList.replaceChildren(...selected.frames.map((frame) => {
      const item = document.createElement('li');
      const image = document.createElement('span');
      image.className = 'food-sprite';
      image.setAttribute('aria-hidden', 'true');
      image.style.backgroundImage = `url("${import.meta.env.BASE_URL}${texture.url}")`;
      image.style.backgroundPosition = `-${frame.rect[0]}px -${frame.rect[1]}px`;
      const label = document.createElement('span');
      label.textContent = frame.name;
      item.append(image, label);
      return item;
    }));
  };
  const onPause = (): void => { updatePause(togglePause()); };
  const onPose = (): void => { pose.textContent = togglePose() ? 'Corps en ligne' : 'Corps en courbe'; };
  biome.addEventListener('change', select);
  pause.addEventListener('click', onPause);
  pose.addEventListener('click', onPose);
  biome.disabled = pause.disabled = pose.disabled = false;
  updatePause(false);
  pose.textContent = 'Corps en ligne';
  select();
  return {
    updatePause,
    dispose: () => {
      biome.removeEventListener('change', select);
      pause.removeEventListener('click', onPause);
      pose.removeEventListener('click', onPose);
      biome.disabled = pause.disabled = pose.disabled = true;
    },
  };
}
