/// Whether [url] is a web address an in-house ad picture may load from.
/// iOS resolves anything else (an empty string included) as a file:///
/// URI, so nothing else may reach Image.network.
bool isWebImageUrl(String url) =>
    url.startsWith('http://') || url.startsWith('https://');
