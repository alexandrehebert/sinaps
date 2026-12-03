import assert from 'node:assert/strict';
import { EventEmitter } from 'node:events';
import { test } from 'node:test';
import { onSceneEnd } from '../src/game/lifecycle.ts';

test('scene cleanup handles direct destruction as well as shutdown, once per lifecycle', () => {
  for (const first of ['destroy', 'shutdown']) {
    const events = new EventEmitter();
    let disposed = 0;
    onSceneEnd(events, () => { disposed++; });
    events.emit(first);
    assert.equal(disposed, 1);
    assert.equal(events.listenerCount('destroy'), 0);
    assert.equal(events.listenerCount('shutdown'), 0);
    events.emit('destroy');
    events.emit('shutdown');
    assert.equal(disposed, 1);
    // Restarting the same scene installs one fresh cleanup, without retaining the old one.
    onSceneEnd(events, () => { disposed++; });
    events.emit(first);
    assert.equal(disposed, 2);
    assert.equal(events.eventNames().length, 0);
  }
});
