{{flutter_js}}
{{flutter_build_config}}

// The debug server serves Dart modules dynamically. Cache the standalone build.
if ("serviceWorker" in navigator &&
    _flutter.buildConfig.builds.some((build) => build.compileTarget === "dart2js")) {
  navigator.serviceWorker.register("offline-worker.js").catch((error) => {
    console.warn("Could not enable offline startup", error);
  });
}

_flutter.loader.load({config: {canvasKitVariant: "full"}});
