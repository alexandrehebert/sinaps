import Phaser from 'phaser';

/** Deliberately isolated experiment with stock Rope, not a production snake. */
export class RopeStudy {
  readonly object: Phaser.GameObjects.Rope;
  curved = true;
  private readonly curvedPoints: readonly Phaser.Types.Math.Vector2Like[];
  private readonly straightPoints: readonly Phaser.Types.Math.Vector2Like[];

  constructor(scene: Phaser.Scene, textureKey: string) {
    const points: Phaser.Types.Math.Vector2Like[] = [];
    // Begin at a body section, round one corner, and finish on the fixed neck socket.
    for (let step = 0; step <= 28; step++) points.push({ x: 175, y: 445 - step * 4 });
    for (let step = 1; step <= 16; step++) {
      const t = step / 16;
      points.push({ x: 175 * (1 - t) ** 2 + 2 * 175 * t * (1 - t) + 204 * t ** 2, y: 333 * (1 - t) ** 2 + 2 * 304 * t * (1 - t) + 304 * t ** 2 });
    }
    for (let step = 1; step <= 60; step++) points.push({ x: 204 + (445 - 204) * step / 60, y: 304 });
    this.curvedPoints = points;
    this.straightPoints = points.map((_, index) => ({ x: 175 + (445 - 175) * index / (points.length - 1), y: 304 }));
    this.object = scene.add.rope(0, 0, textureKey, undefined, points.map((point) => ({ ...point })));
  }

  update(seconds: number, reducedMotion: boolean): void {
    const base = this.curved ? this.curvedPoints : this.straightPoints;
    // Mutate existing points; retain the Game Object and its buffers between frames.
    for (let index = 0; index < this.object.points.length; index++) {
      const point = this.object.points[index];
      const source = base[index];
      if (!point || !source) continue;
      const envelope = Math.sin(Math.PI * index / (base.length - 1)) ** 2;
      point.x = source.x;
      point.y = source.y + (reducedMotion ? 0 : Math.sin(seconds * 2 - index * 0.08) * 1.3 * envelope);
    }
    this.object.setDirty();
  }
}
