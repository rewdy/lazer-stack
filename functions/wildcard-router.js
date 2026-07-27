function handler(event) {
  var request = event.request;
  var host = request.headers.host.value.toLowerCase().split(':')[0];
  var suffix = '.__ROOT_DOMAIN__';

  if (host.slice(-suffix.length) !== suffix) {
    return request;
  }

  var site = host.slice(0, -suffix.length);
  if (!/^[a-z0-9]([a-z0-9-]*[a-z0-9])?$/.test(site)) {
    return request;
  }

  var uri = request.uri;
  var hasExtension = /\/[^/]+\.[^/]+$/.test(uri);

  if (uri === '/' || !hasExtension) {
    request.uri = '/' + site + '/index.html';
  } else {
    request.uri = '/' + site + uri;
  }

  return request;
}
