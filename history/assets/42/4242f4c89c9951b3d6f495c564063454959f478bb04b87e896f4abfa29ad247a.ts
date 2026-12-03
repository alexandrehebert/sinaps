interface LifecycleEvents {
  once(event: string, listener: () => void): unknown;
  off(event: string, listener: () => void): unknown;
}

/** Game destruction can emit destroy directly, without first shutting down a scene. */
export function onSceneEnd(events: LifecycleEvents, dispose: () => void): void {
  let disposed = false;
  const cleanup = (): void => {
    if (disposed) return;
    disposed = true;
    events.off('shutdown', cleanup);
    events.off('destroy', cleanup);
    dispose();
  };
  events.once('shutdown', cleanup);
  events.once('destroy', cleanup);
}
