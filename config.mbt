///|
pub(all) enum ATagMode {
  Link
  Node
}

///|
pub(all) struct Config {
  module_prefix : String
  indent : String?
  a_tag_mode : ATagMode
  convert_comments : Bool
  use_named_functions : Bool
  use_reverse_pipe : Bool
}

///|
pub impl Default for Config with default() {
  {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: Link,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: true,
  }
}
