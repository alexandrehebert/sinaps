import type Phaser from 'phaser';
import { setLoadStatus, showError } from '../ui/review-ui.ts';
import { onSceneEnd } from './lifecycle.ts';

export function assetUrl(path: string): string { return `${import.meta.env.BASE_URL}${path}`; }

/** Phaser awaits its loader queue, not arbitrary async preload methods. */
export function trackLoading(scene: Phaser.Scene): () => boolean {
  let failed = false;
  const progress = (fraction: number): void => { setLoadStatus(`Chargement des ressources · ${Math.round(fraction * 100)} %`); };
  const error = (file: Phaser.Loader.File): void => {
    failed = true;
    showError(new Error(`Ressource indisponible : ${file.key}`));
  };
  scene.load.on('progress', progress);
  scene.load.on('loaderror', error);
  onSceneEnd(scene.events, () => {
    scene.load.off('progress', progress);
    scene.load.off('loaderror', error);
  });
  return () => failed;
}
