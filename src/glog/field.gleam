import gleam/dynamic.{type Dynamic}

/// Field representation
pub type Field {
  Field(key: String, value: Dynamic)
}

/// Fetches key from Field
pub fn key(field: Field) -> String {
  field.key
}

/// Fetches value from Field
pub fn value(field: Field) -> Dynamic {
  field.value
}

/// Initializes a new Field
pub fn new(key: String, value: a) -> Field {
  Field(key, to_dynamic(value))
}

/// Type alias representing a Field list
pub type Fields =
  List(Field)

@external(erlang, "glog_ffi", "to_dynamic")
fn to_dynamic(a: a) -> Dynamic
