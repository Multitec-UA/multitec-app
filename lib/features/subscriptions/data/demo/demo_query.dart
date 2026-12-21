/// A `?name=value` option of the demo web build's address (for example
/// `?claude=two` or `?photo=0`); null when absent.
String? demoQuery(String name) => Uri.base.queryParameters[name];
