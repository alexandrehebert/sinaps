export interface Point { readonly x: number; readonly y: number }

/** Source-space registration is shared by every fitted layer, independent of Phaser. */
export function registeredPoint(point: Point, pivot: Point, world: Point, angle: number): Point {
  const x = point.x - pivot.x;
  const y = point.y - pivot.y;
  const cos = Math.cos(angle);
  const sin = Math.sin(angle);
  return { x: world.x + x * cos - y * sin, y: world.y + x * sin + y * cos };
}
