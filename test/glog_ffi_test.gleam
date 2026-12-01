import gleam/dict.{type Dict}
import gleam/dynamic.{type Dynamic}
import gleam/erlang/atom.{type Atom}

pub fn format_test() {
  assert format("~s is ~b", [to_dynamic("glog"), to_dynamic(42)])
    == "glog is 42"
}

pub fn format_bad_template_does_not_crash_test() {
  assert format("~s and ~s", [to_dynamic("one")])
    == "FORMAT ERROR: <<\"~s and ~s\">> - [<<\"one\">>]"
}

pub fn format_report_puts_msg_first_and_prints_strings_raw_test() {
  let report =
    dict.from_list([
      #(atom.create("zoo"), to_dynamic(1)),
      #(atom.create("msg"), to_dynamic("hello")),
      #(atom.create("foo"), to_dynamic("bar")),
      #(atom.create("list"), to_dynamic([1, 2])),
    ])

  assert format_report(report, single_line())
    == "msg: hello\nfoo: bar\nlist: [1,2]\nzoo: 1"
}

pub fn format_report_without_msg_test() {
  let report = dict.from_list([#(atom.create("foo"), to_dynamic("bar"))])

  assert format_report(report, single_line()) == "foo: bar"
}

fn single_line() -> Dict(Atom, Dynamic) {
  dict.from_list([
    #(atom.create("single_line"), to_dynamic(True)),
    #(atom.create("depth"), atom.to_dynamic(atom.create("unlimited"))),
    #(atom.create("chars_limit"), atom.to_dynamic(atom.create("unlimited"))),
  ])
}

fn format_report(report: Dict(Atom, Dynamic), config: Dict(Atom, Dynamic)) {
  chardata_to_string(do_format_report(report, config))
}

@external(erlang, "glog_ffi", "format")
fn format(a: String, b: List(Dynamic)) -> String

@external(erlang, "glog_ffi", "format_report")
fn do_format_report(a: Dict(Atom, Dynamic), b: Dict(Atom, Dynamic)) -> Dynamic

@external(erlang, "unicode", "characters_to_binary")
fn chardata_to_string(a: Dynamic) -> String

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
