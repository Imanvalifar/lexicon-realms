{{flutter_js}}
{{flutter_build_config}}

// Ship one universal renderer so a local installation needs no CDN.
_flutter.loader.load({
  config: {canvasKitVariant: 'full'},
  serviceWorkerSettings: {serviceWorkerVersion: {{flutter_service_worker_version}}}
});
