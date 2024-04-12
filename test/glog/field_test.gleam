import gleeunit/should
import glog/field
import gleam/dynamic

pub fn key_value_test() {
  let f = field.new("foo", "bar")

  f
  |> field.key
  |> should.equal("foo")

  f
  |> field.value
  |> should.equal(dynamic.from("bar"))
}
