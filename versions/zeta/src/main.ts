import Phaser from 'phaser';
import { BootScene } from './game/scenes/BootScene.ts';
import { ReviewScene } from './game/scenes/ReviewScene.ts';
import { showError } from './ui/review-ui.ts';
import './style.css';

try {
  // Rope is WebGL-only: expose failure rather than claim a Canvas fallback.
  const probe = document.createElement('canvas');
  const gl = probe.getContext('webgl2') ?? probe.getContext('webgl');
  if (!gl) throw new Error('WebGL est nécessaire pour cette étude du corps.');
  gl.getExtension('WEBGL_lose_context')?.loseContext();
  const game = new Phaser.Game({
    type: Phaser.WEBGL,
    parent: 'game',
    width: 720,
    height: 740,
    backgroundColor: '#20172c',
    pixelArt: true,
    roundPixels: true,
    autoFocus: false,
    audio: { noAudio: true },
    scale: { mode: Phaser.Scale.FIT, autoCenter: Phaser.Scale.CENTER_BOTH },
    scene: [BootScene, ReviewScene],
    callbacks: {
      postBoot: (instance) => {
        const onLost = (event: Event): void => {
          event.preventDefault();
          showError(new Error('Le contexte graphique a été perdu.'));
        };
        instance.canvas.addEventListener('webglcontextlost', onLost);
        instance.events.once(Phaser.Core.Events.DESTROY, () => instance.canvas.removeEventListener('webglcontextlost', onLost));
      },
    },
  });
  if (import.meta.hot) import.meta.hot.dispose(() => { game.destroy(true); });
} catch (error) { showError(error); }
