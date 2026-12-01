import gleam/dynamic.{type Dynamic}

pub fn format_test() {
  assert format("~s is ~b", [to_dynamic("glog"), to_dynamic(42)])
    == "glog is 42"
}

pub fn format_bad_template_does_not_crash_test() {
  assert format("~s and ~s", [to_dynamic("one")])
    == "FORMAT ERROR: <<\"~s and ~s\">> - [<<\"one\">>]"
}

@external(erlang, "glog_ffi", "format")
fn format(a: String, b: List(Dynamic)) -> String

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
