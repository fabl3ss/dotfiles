// Adapt Pi Voice without modifying the managed npm package.
export function installVoiceEverywhere(pi, voice, matchesKey) {
  let tui;
  let unsubscribe;
  let stopped = false;

  function withFocusedPaste(ctx) {
    const target = tui?.getFocusedComponent();
    return {
      ...ctx,
      ui: {
        ...ctx.ui,
        pasteToEditor(text) {
          if (target?.handleInput && tui?.getFocusedComponent() === target) {
            // Bracketed paste inserts text without interpreting it as shortcuts.
            target.handleInput(`\x1b[200~${text}\x1b[201~`);
            tui.requestRender();
          } else {
            ctx.ui.pasteToEditor(text);
            if (target) ctx.ui.notify("Voice input changed focus. Transcript kept in the main editor.", "warning");
          }
        },
      },
    };
  }

  const adapter = new Proxy(pi, {
    get(target, key) {
      if (key === "registerShortcut") {
        return (shortcut, options) => {
          // Keep registration for shortcut discovery, but intercept the key before
          // focus routing so dialogs and overlays receive the same capability.
          target.registerShortcut(shortcut, {
            ...options,
            handler: (ctx) => options.handler(withFocusedPaste(ctx)),
          });
          target.on("session_start", (_event, ctx) => {
            if (ctx.mode !== "tui") return;
            stopped = false;
            // An empty widget obtains the active renderer without replacing UI.
            ctx.ui.setWidget("voice-everywhere-renderer", (renderer) => {
              tui = renderer;
              return { render: () => [], invalidate() {} };
            });
            unsubscribe?.();
            unsubscribe = ctx.ui.onTerminalInput((data) => {
              if (stopped || !matchesKey(data, shortcut)) return;
              // Snapshot focus synchronously: runtime loading can be asynchronous.
              const focusedContext = withFocusedPaste(ctx);
              Promise.resolve().then(() => options.handler(focusedContext)).catch((error) => {
                if (!stopped) ctx.ui.notify(`Pi Voice: ${error instanceof Error ? error.message : String(error)}`, "error");
              });
              return { consume: true };
            });
          });
        };
      }
      if (key === "registerCommand") {
        return (name, options) => target.registerCommand(name, {
          ...options,
          handler: (args, ctx) => options.handler(args, withFocusedPaste(ctx)),
        });
      }
      const value = Reflect.get(target, key);
      return typeof value === "function" ? value.bind(target) : value;
    },
  });

  voice(adapter);
  pi.on("session_shutdown", (_event, ctx) => {
    stopped = true;
    unsubscribe?.();
    unsubscribe = undefined;
    tui = undefined;
    if (ctx.mode === "tui") ctx.ui.setWidget("voice-everywhere-renderer", undefined);
  });
}
