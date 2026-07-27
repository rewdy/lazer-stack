function handler(event) {
  var request = event.request;
  var host = request.headers.host.value.toLowerCase().split(':')[0];

  if (host === 'www.__ROOT_DOMAIN__') {
    return {
      statusCode: 301,
      statusDescription: 'Moved Permanently',
      headers: {
        location: {
          value: 'https://__ROOT_DOMAIN__' + request.uri
        }
      }
    };
  }

  return request;
}
