import gleam/dynamic
import glog/field

pub fn key_value_test() {
  let f = field.new("foo", "bar")

  assert field.key(f) == "foo"
  assert field.value(f) == dynamic.string("bar")
}
