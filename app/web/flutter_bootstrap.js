{{flutter_js}}
{{flutter_build_config}}

const buildVersion = {{flutter_service_worker_version}};

for (const build of _flutter.buildConfig.builds) {
  if (build.mainJsPath) build.mainJsPath += `?v=${buildVersion}`;
}

const originalFetch = window.fetch;

window.fetch = (input, init) => {
  if (typeof input === 'string') {
    const url = new URL(input, document.baseURI);

    if (url.origin === location.origin && url.pathname.startsWith('/assets/')) {
      url.searchParams.set('v', buildVersion);
      input = url.href;
    }
  }

  return originalFetch(input, init);
};

_flutter.loader.load({
  serviceWorkerSettings: { serviceWorkerVersion: buildVersion },
});
