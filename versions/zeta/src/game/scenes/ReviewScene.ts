import Phaser from 'phaser';
import { parseCharlieRegistration } from '../../assets/contracts.ts';
import type { FoodBiome, ReuseManifest } from '../../assets/contracts.ts';
import { ReviewClock } from '../../domain/review-clock.ts';
import { connectReviewUi, setLoadStatus, showError } from '../../ui/review-ui.ts';
import { assetUrl, trackLoading } from '../loading.ts';
import { FittedHead } from '../views/FittedHead.ts';
import { RopeStudy } from '../views/RopeStudy.ts';
import { onSceneEnd } from '../lifecycle.ts';

export class ReviewScene extends Phaser.Scene {
  private manifest!: ReuseManifest;
  private failed: () => boolean = () => false;
  private clock = new ReviewClock();
  private head: FittedHead | undefined;
  private rope: RopeStudy | undefined;
  private foods: Phaser.GameObjects.Image[] = [];
  private reducedMotion = false;

  constructor() { super('Review'); }

  init(data: { manifest: ReuseManifest }): void {
    this.manifest = data.manifest;
    this.clock = new ReviewClock();
    this.head = undefined;
    this.rope = undefined;
    this.foods = [];
  }

  preload(): void {
    this.failed = trackLoading(this);
    for (const texture of this.manifest.textures) {
      if (!this.textures.exists(texture.key)) this.load.image(texture.key, assetUrl(texture.url));
    }
    if (!this.cache.json.exists('charlie-registration')) this.load.json('charlie-registration', assetUrl(this.manifest.charlie.manifestUrl));
  }

  create(): void {
    if (this.failed()) return;
    try {
      const raw: unknown = this.cache.json.get('charlie-registration');
      const registration = parseCharlieRegistration(raw);
      this.buildTerrain();
      const bodyKey = this.manifest.charlie.textureKeys['body'];
      if (!bodyKey) throw new Error('Texture du corps absente.');
      this.rope = new RopeStudy(this, bodyKey);
      this.head = new FittedHead(this, this.manifest.charlie.textureKeys, registration);
      this.buildMasterComparison();
      const media = window.matchMedia('(prefers-reduced-motion: reduce)');
      this.reducedMotion = media.matches;
      const onMotion = (): void => { this.reducedMotion = media.matches; };
      media.addEventListener('change', onMotion);
      const ui = connectReviewUi(this.manifest, (biome) => this.showBiome(biome), () => {
        this.clock.toggle();
        return this.clock.paused;
      }, () => {
        if (!this.rope) return true;
        this.rope.curved = !this.rope.curved;
        // A requested pose change should be visible even while paused.
        this.rope.update(this.clock.elapsed, this.reducedMotion);
        return this.rope.curved;
      });
      const suspend = (): void => {
        this.clock.suspend();
        ui.updatePause(true);
      };
      this.game.events.on(Phaser.Core.Events.BLUR, suspend);
      this.game.events.on(Phaser.Core.Events.HIDDEN, suspend);
      // Visibility may have changed while the loader was active, before these listeners existed.
      if (document.hidden || !document.hasFocus()) suspend();
      onSceneEnd(this.events, () => {
        ui.dispose();
        media.removeEventListener('change', onMotion);
        this.game.events.off(Phaser.Core.Events.BLUR, suspend);
        this.game.events.off(Phaser.Core.Events.HIDDEN, suspend);
        this.foods = [];
        this.head = undefined;
        this.rope = undefined;
      });
      this.game.canvas.dataset['scene'] = 'review';
      setLoadStatus('Atelier chargé · 72 aliments · dessins proposés');
    } catch (error) {
      this.clock.suspend();
      showError(error);
    }
  }

  override update(_time: number, delta: number): void {
    this.clock.advance(delta);
    this.rope?.update(this.clock.elapsed, this.reducedMotion);
    this.head?.update(this.clock.elapsed, this.reducedMotion);
  }

  private terrainKey(name: string): string {
    const key = this.manifest.terrain.textureKeys[name];
    if (!key) throw new Error(`Texture terrain absente : ${name}`);
    return key;
  }

  private buildTerrain(): void {
    this.add.text(72, 42, 'FORÊT CRÉPUSCULAIRE', { fontFamily: 'Georgia, serif', fontSize: '18px', color: '#e9d5a9', letterSpacing: 2 });
    for (let y = 0; y < 10; y++) {
      for (let x = 0; x < 12; x++) {
        this.add.image(72 + x * 48, 86 + y * 48, this.terrainKey(`floor_${(x * 3 + y * 5) % 4}`)).setOrigin(0);
      }
    }
    const border = this.add.graphics();
    border.lineStyle(1, 0xcab580, 0.6).strokeRect(72, 86, 576, 480);
    const foliagePositions: readonly (readonly [number, number])[] = [[108, 92], [275, 92], [580, 92], [90, 526], [470, 548], [625, 480]];
    for (const [x, y] of foliagePositions) {
      this.add.image(x, y, this.terrainKey('foliage'));
    }
    this.add.image(110, 160, this.terrainKey('lantern'));
    this.add.image(600, 490, this.terrainKey('lantern'));
    this.add.image(598, 118, this.terrainKey('rock_flowers'));
    this.add.image(270, 182, this.terrainKey('wall'));
    this.add.text(98, 510, 'Ruban expérimental · pose Est', { fontFamily: 'sans-serif', fontSize: '15px', color: '#f0e4cf', backgroundColor: '#241a30', padding: { x: 10, y: 7 } });
  }

  private buildMasterComparison(): void {
    this.add.text(72, 601, 'LA POSE MAÎTRE CONSERVÉE', { fontFamily: 'sans-serif', fontSize: '13px', color: '#beaacc', letterSpacing: 1 });
    const master = this.manifest.charlie.textureKeys['master'];
    if (master) this.add.image(148, 635, master).setOrigin(0);
    this.add.text(72, 700, 'Le ruban ci-dessus étire la texture ; sa continuité reste à évaluer.', { fontFamily: 'sans-serif', fontSize: '14px', color: '#b8a7bd' });
  }

  private showBiome(biome: FoodBiome): void {
    for (const image of this.foods) image.destroy();
    this.foods = [];
    const texture = this.textures.get(biome.textureKey);
    for (const frame of biome.frames) {
      if (!texture.has(frame.id)) texture.add(frame.id, 0, ...frame.rect);
    }
    const first = biome.frames[0];
    if (first) this.foods.push(this.add.image(570, 304, biome.textureKey, first.id));
  }
}
