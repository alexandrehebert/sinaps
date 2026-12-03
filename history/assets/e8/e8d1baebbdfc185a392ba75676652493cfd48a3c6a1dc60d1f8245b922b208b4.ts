/** Cosmetic time only. Future grid simulation must own its own fixed ticks. */
export class ReviewClock {
  elapsed = 0;
  paused = false;

  advance(deltaMs: number): void {
    if (!this.paused && Number.isFinite(deltaMs) && deltaMs > 0) {
      // Never replay a hidden tab's elapsed time as a large animation jump.
      this.elapsed += Math.min(deltaMs, 50) / 1000;
    }
  }

  suspend(): void { this.paused = true; }
  toggle(): void { this.paused = !this.paused; }
}
