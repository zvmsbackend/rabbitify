///|
pub fn convert(html : String) -> String {
  convert_with(html, Config::default())
}

///|
pub fn convert_with(html : String, config : Config) -> String {
  let doc = @html.parse(html)
  do_convert_document(doc, config)
}

///|
pub fn convert_document(doc : @html.Document, config : Config) -> String {
  do_convert_document(doc, config)
}
