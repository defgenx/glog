import gleam/dynamic.{type Dynamic}

/// A value passed to a format template
pub type Arg {
  Arg(value: Dynamic)
}

/// Fetches value from Arg
pub fn value(field: Arg) -> Dynamic {
  field.value
}

/// Initializes a new Arg
pub fn new(value: a) -> Arg {
  Arg(to_dynamic(value))
}

/// Type alias representing an Arg list
pub type Args =
  List(Arg)

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
