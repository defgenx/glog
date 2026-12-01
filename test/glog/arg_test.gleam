import gleam/dynamic
import glog/arg

pub fn value_test() {
  assert arg.value(arg.new("foo")) == dynamic.string("foo")
}
