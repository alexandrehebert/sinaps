import Phaser from 'phaser';
import type { CharlieRegistration } from '../../assets/contracts.ts';
import { registeredPoint } from '../../domain/registration.ts';

/** Rigid source-registered proof; it does not port Epsilon's neck deformation. */
export class FittedHead {
  readonly root: Phaser.GameObjects.Container;
  private readonly ends: Phaser.GameObjects.Container;

  constructor(scene: Phaser.Scene, keys: Readonly<Record<string, string>>, registration: CharlieRegistration) {
    const [socketX, socketY] = registration.bodySocket;
    const [clothX, clothY] = registration.clothPivot;
    this.root = scene.add.container(445, 304);
    const sourceOrigin = registeredPoint({ x: 0, y: 0 }, { x: socketX, y: socketY }, { x: 0, y: 0 }, 0);
    const head = scene.add.image(sourceOrigin.x, sourceOrigin.y, this.key(keys, 'head_neck')).setOrigin(0);
    const collar = scene.add.image(sourceOrigin.x, sourceOrigin.y, this.key(keys, 'collar_front')).setOrigin(0);
    const cloth = scene.add.image(-clothX, -clothY, this.key(keys, 'cloth_ends')).setOrigin(0);
    this.ends = scene.add.container(clothX - socketX, clothY - socketY, [cloth]);
    this.root.add([head, this.ends, collar]);
  }

  update(seconds: number, reducedMotion: boolean): void {
    this.ends.rotation = reducedMotion ? 0 : Math.sin(seconds * 2) * 0.045;
  }

  private key(keys: Readonly<Record<string, string>>, name: string): string {
    const key = keys[name];
    if (!key) throw new Error(`Couche Charlie absente : ${name}`);
    return key;
  }
}
