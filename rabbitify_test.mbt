///|
test "convert simple div" {
  let html = "<div>hello</div>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.div <| \"hello\"")
}

///|
test "convert div with id and class" {
  let html = "<div id=\"main\" class=\"container\">hello</div>"
  let result = @rabbitify.convert(html)
  inspect(
    result,
    content="@html.div(id=\"main\", class=\"container\") <| \"hello\"",
  )
}

///|
test "convert div with style" {
  let html = "<p style=\"color: red\">text</p>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.p(style=[\"color:red\"]) <| \"text\"")
}

///|
test "convert void element" {
  let html = "<br>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.br()")
}

///|
test "convert img with attributes" {
  let html = "<img src=\"photo.png\" alt=\"A photo\">"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.img(src=\"photo.png\", alt=\"A photo\")")
}

///|
test "convert nested elements" {
  let html = "<ul><li>item1</li><li>item2</li></ul>"
  let result = @rabbitify.convert(html)
  inspect(
    result,
    content="@html.ul <| [@html.li <| \"item1\", @html.li <| \"item2\"]",
  )
}

///|
test "convert no reverse pipe" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: false,
  }
  let html = "<div>hello</div>"
  let result = @rabbitify.convert_with(html, config)
  inspect(result, content="@html.div(\"hello\")")
}

///|
test "convert unknown tag falls back to node" {
  let html = "<my-custom>content</my-custom>"
  let result = @rabbitify.convert(html)
  assert_eq(
    result, "@html.node(\"my-custom\", @html.Attrs::build()) <| \"content\"",
  )
}

///|
test "convert disabled button uses property" {
  let html = "<button disabled>Click</button>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.button(disabled=true) <| \"Click\"")
}

///|
test "convert a tag with Link mode uses named function" {
  let html = "<a href=\"/home\">Home</a>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.a(href=\"/home\") <| \"Home\"")
}

///|
test "convert a tag with Node mode falls back to node" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Node,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: true,
  }
  let html = "<a href=\"/home\">Home</a>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"a\", @html.Attrs::build().href(\"/home\")) <| \"Home\"",
  )
}

///|
test "convert empty body produces nothing" {
  let html = "<body></body>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.nothing")
}

///|
test "convert fragment with multiple elements" {
  let html = "<p>first</p><p>second</p>"
  let config = @rabbitify.Config::default()
  let doc = @html.parse(html)
  let result = @rabbitify.convert_document(doc, config)
  assert_true(result.contains("fragment"))
  assert_true(result.contains("@html.p <| \"first\""))
  assert_true(result.contains("@html.p <| \"second\""))
}

///|
test "convert comment with convert_comments enabled" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: true,
    use_named_functions: true,
    use_reverse_pipe: true,
  }
  let html = "<div><!-- my comment -->hello</div>"
  let result = @rabbitify.convert_with(html, config)
  assert_true(result.contains("// my comment"))
}

///|
test "convert style with multiple properties" {
  let html = "<div style=\"color:red;font-size:14px\">text</div>"
  let result = @rabbitify.convert(html)
  assert_eq(
    result, "@html.div(style=[\"color:red\", \"font-size:14px\"]) <| \"text\"",
  )
}

///|
test "convert node with unknown attrs uses builder methods" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Node,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: true,
  }
  let html = "<custom data-id=\"42\" role=\"button\">hi</custom>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"custom\", @html.Attrs::build().data_set(\"id\", \"42\").role(\"button\")) <| \"hi\"",
  )
}

///|
test "convert aria attribute" {
  let html = "<div aria-label=\"close\">x</div>"
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Node,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: true,
  }
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.div(attrs=@html.Attrs::build().aria_label(\"close\")) <| \"x\"",
  )
}

///|
test "convert use_named_functions false uses node for all" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: true,
  }
  let html = "<div>hello</div>"
  let result = @rabbitify.convert_with(html, config)
  inspect(
    result,
    content="@html.node(\"div\", @html.Attrs::build()) <| \"hello\"",
  )
}

///|
test "convert use_named_functions false with style and attrs" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: false,
  }
  let html = "<p class=\"intro\" style=\"color:blue\">text</p>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"p\", @html.Attrs::build().class(\"intro\").style(\"color\", \"blue\"), \"text\")",
  )
}

///|
test "convert void element no children" {
  let html = "<hr>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.hr()")
}

///|
test "convert input element with type" {
  let html = "<input type=\"text\" name=\"q\">"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("input_type="))
  assert_true(result.contains("Text"))
}

///|
test "convert duplicate attribute dedup" {
  let html = "<div class=\"a\" class=\"b\">text</div>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.div(class=\"a\") <| \"text\"")
}

///|
test "convert empty style ignored" {
  let html = "<div style=\"\">text</div>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.div <| \"text\"")
}

///|
test "convert element with fallback attrs" {
  let html = "<div data-x=\"1\" role=\"main\">text</div>"
  let result = @rabbitify.convert(html)
  assert_eq(
    result, "@html.div(attrs=@html.Attrs::build().data_set(\"x\", \"1\").role(\"main\")) <| \"text\"",
  )
}

///|
test "convert node mode with text child" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: true,
  }
  let html = "<custom>text</custom>"
  let result = @rabbitify.convert_with(html, config)
  inspect(
    result,
    content="@html.node(\"custom\", @html.Attrs::build()) <| \"text\"",
  )
}

///|
test "convert inline children with no reverse pipe" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: false,
  }
  let html = "<ul><li>a</li><li>b</li></ul>"
  let result = @rabbitify.convert_with(html, config)
  inspect(result, content="@html.ul([@html.li(\"a\"), @html.li(\"b\")])")
}

///|
test "convert node element with data-attr no reverse pipe" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Node,
    convert_comments: false,
    use_named_functions: true,
    use_reverse_pipe: false,
  }
  let html = "<a href=\"/home\">Home</a>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"a\", @html.Attrs::build().href(\"/home\"), \"Home\")",
  )
}

///|
test "convert element with title and hidden" {
  let html = "<span title=\"tip\" hidden>secret</span>"
  let result = @rabbitify.convert(html)
  inspect(
    result,
    content="@html.span(title=\"tip\", hidden=true) <| \"secret\"",
  )
}

///|
test "convert style with empty segment" {
  let html = "<p style=\";color:red\">text</p>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.p(style=[\"color:red\"]) <| \"text\"")
}

///|
test "convert attribute without colon in style ignored gracefully" {
  let html = "<p style=\"nocolonher\">text</p>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.p <| \"text\"")
}

///|
test "convert id and title attrs as common named params" {
  let html = "<span id=\"x\" title=\"tip\">hi</span>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.span(id=\"x\", title=\"tip\") <| \"hi\"")
}

///|
test "convert DomBoolProperty attr like hidden" {
  let html = "<div hidden>secret</div>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.div(hidden=true) <| \"secret\"")
}

///|
test "convert DomStringProperty attr like href on unknown tag" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Node,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: true,
  }
  let html = "<custom href=\"/style.css\">hi</custom>"
  let result = @rabbitify.convert_with(html, config)
  assert_true(result.contains("href(\"/style.css\")"))
}

///|
test "convert onclick event handler as fallback" {
  let html = "<button onclick=\"alert()\">Click</button>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("attrs="))
  assert_true(result.contains("onclick"))
}

///|
test "convert element with named args and fallback attrs" {
  let html = "<button class=\"btn\" data-foo=\"bar\">Go</button>"
  let result = @rabbitify.convert(html)
  assert_eq(
    result, "@html.button(class=\"btn\", attrs=@html.Attrs::build().data_set(\"foo\", \"bar\")) <| \"Go\"",
  )
}

///|
test "convert void element with attribute" {
  let html = "<hr class=\"sep\">"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.hr(class=\"sep\")")
}

///|
test "convert input with type=submit" {
  let html = "<input type=\"submit\">"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("Submit"))
}

///|
test "convert disabled with value true" {
  let html = "<button disabled=\"true\">Go</button>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.button(disabled=true) <| \"Go\"")
}

///|
test "convert int attr width on img" {
  let html = "<img src=\"x.png\" width=\"100\" height=\"50\">"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("width=\"100\""))
  assert_true(result.contains("height=\"50\""))
}

///|
test "convert aria-valuenow" {
  let html = "<div aria-valuenow=\"50\">half</div>"
  let result = @rabbitify.convert(html)
  assert_eq(
    result, "@html.div(attrs=@html.Attrs::build().aria_valuenow(\"50\")) <| \"half\"",
  )
}

///|
test "convert hx attributes as fallback" {
  let html = "<div hx-get=\"/api\">text</div>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("// TODO: unsupported attr: hx-get"))
}

///|
test "convert text with quotes" {
  let html = "<p>say \"hi\"</p>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("\\\""))
}

///|
test "convert empty style attr is skipped" {
  let html = "<div style=\"  \">text</div>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.div <| \"text\"")
}

///|
test "convert id and hidden together" {
  let html = "<span id=\"x\" hidden>secret</span>"
  let result = @rabbitify.convert(html)
  inspect(result, content="@html.span(id=\"x\", hidden=true) <| \"secret\"")
}

///|
test "convert select with name and disabled" {
  let html = "<select name=\"opts\" disabled><option>one</option></select>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("disabled=true"))
  assert_true(result.contains("name=\"opts\""))
}

///|
test "convert option with selected" {
  let html = "<option selected>one</option>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("selected=true"))
}

///|
test "convert node with no children no reverse pipe" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: false,
  }
  let html = "<custom>hi</custom>"
  let result = @rabbitify.convert_with(html, config)
  inspect(
    result,
    content="@html.node(\"custom\", @html.Attrs::build(), \"hi\")",
  )
}

///|
test "convert node with class and style no named functions" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: false,
  }
  let html = "<custom class=\"foo\" style=\"color:red\">hi</custom>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"custom\", @html.Attrs::build().class(\"foo\").style(\"color\", \"red\"), \"hi\")",
  )
}

///|
test "convert element with style and attr chain" {
  let html = "<div class=\"x\" style=\"color:red\" data-id=\"1\">text</div>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("style=[\"color:red\"]"))
  assert_true(result.contains("class=\"x\""))
  assert_true(result.contains("data_set(\"id\", \"1\")"))
}

///|
test "convert boolean attr on node element" {
  let config : @rabbitify.Config = {
    module_prefix: "@html.",
    indent: Some("  "),
    a_tag_mode: @rabbitify.Link,
    convert_comments: false,
    use_named_functions: false,
    use_reverse_pipe: true,
  }
  let html = "<custom disabled>hi</custom>"
  let result = @rabbitify.convert_with(html, config)
  assert_eq(
    result, "@html.node(\"custom\", @html.Attrs::build().disabled(true)) <| \"hi\"",
  )
}

///|
test "convert link tag (void with attrs)" {
  let html = "<div><link rel=\"stylesheet\" href=\"/style.css\"></div>"
  let result = @rabbitify.convert(html)
  assert_true(result.contains("@html.link"))
}
