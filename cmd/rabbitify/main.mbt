///|
using @argparse {type Command}

///|
fn[T] die(msg : String) -> T {
  println(msg)
  panic()
}

///|
async fn main {
  let cmd = Command(
    "rabbitify",
    flags=[
      FlagArg("named", about="Use named functions (default)"),
      FlagArg("no-named", about="Use node() for all elements"),
      FlagArg("pipe", about="Use reverse pipe <| (default)"),
      FlagArg("no-pipe", about="Use positional children"),
      FlagArg("comments", about="Preserve HTML comments"),
      FlagArg("no-prefix", about="Omit module prefix"),
    ],
    options=[
      OptionArg("output", short='o', about="Output file path"),
      OptionArg("prefix", short='p', about="Module prefix", default_values=[
        "@html.",
      ]),
      OptionArg("indent", short='i', about="Indent string or 'none'", default_values=[
        "  ",
      ]),
      OptionArg("a-tag", about="<a> tag mode: link or node", default_values=[
        "link",
      ]),
    ],
    positionals=[
      PositionArg("input", about="HTML input file (stdin if omitted)"),
    ],
    about="Convert HTML to rabbita MoonBit code",
    version="0.1.0",
  )

  let matches = cmd.parse() catch { _ => die(cmd.render_help()) }

  let prefix = match matches.flags.get("no-prefix") {
    Some(true) => ""
    _ =>
      match matches.values.get("prefix") {
        Some([p, ..]) => p
        _ => "@html."
      }
  }

  let indent = match matches.values.get("indent") {
    Some(["none", ..]) => None
    Some([s, ..]) => Some(s)
    _ => Some("  ")
  }

  let a_tag_mode = match matches.values.get("a-tag") {
    Some(["node", ..]) => @lib.Node
    _ => @lib.Link
  }

  let use_named_functions = !(matches.flags.get("no-named") is Some(true))
  let use_reverse_pipe = !(matches.flags.get("no-pipe") is Some(true))
  let convert_comments = matches.flags.get("comments") is Some(true)

  let config : @lib.Config = {
    module_prefix: prefix,
    indent,
    a_tag_mode,
    convert_comments,
    use_named_functions,
    use_reverse_pipe,
  }

  let html : String = match matches.values.get("input") {
    Some([path, ..]) =>
      @fs.read_file_to_string(path) catch {
        e => die("Error reading \{path}: \{e.to_repr()}")
      }
    _ => @stdio.stdin.read_all().text()
  }

  let result = @lib.convert_with(html, config)

  match matches.values.get("output") {
    Some([out_path, ..]) =>
      try @fs.write_string_to_file(out_path, result) |> ignore catch {
        e => die("Error writing \{out_path}: \{e.to_repr()}")
      }
    _ => println(result)
  }
}
