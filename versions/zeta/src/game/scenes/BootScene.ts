import Phaser from 'phaser';
import { parseReuseManifest } from '../../assets/contracts.ts';
import { assetUrl, trackLoading } from '../loading.ts';
import { showError } from '../../ui/review-ui.ts';

export class BootScene extends Phaser.Scene {
  private failed: () => boolean = () => false;

  constructor() { super('Boot'); }

  preload(): void {
    this.failed = trackLoading(this);
    this.load.json('reuse-manifest', assetUrl('assets/reuse-manifest.json'));
  }

  create(): void {
    if (this.failed()) return;
    try {
      const raw: unknown = this.cache.json.get('reuse-manifest');
      this.scene.start('Review', { manifest: parseReuseManifest(raw) });
    } catch (error) { showError(error); }
  }
}
