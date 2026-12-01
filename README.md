# glog

[![Package Version](https://img.shields.io/hexpm/v/glog)](https://hex.pm/packages/glog)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/glog/)

A Gleam implementation of Erlang logger inspired from [Logrus](https://github.com/sirupsen/logrus) API.

![](assets/small_glog_logo.png)

## Task List

- [x] Write documentation
- [x] Add unit tests
- [x] Improve API with `add_error`, `add_result` `add_option`...
- [ ] Add an API to configure the logger (custom configuration file)

## Usage

The Erlang logger is asynchronous by default, please read the [logger chapter](https://www.erlang.org/doc/apps/kernel/logger_chapter.html#message-queue-length)

```gleam
import glog
import glog/arg
import glog/field
import glog/level

pub fn main() {
  let assert Ok(Nil) = glog.set_primary_log_level(level.Level(level.Info))
  let assert Ok(Nil) = glog.set_default_config()

  glog.new()
  |> glog.add("foo", "bar")
  |> glog.add_field(field.new("woo", "zoo"))
  |> glog.infof("I'll be ~s", [arg.new("back")])
}
```

prints

```
2026-01-01T12:00:00.000000+00:00 info: msg: I'll be back, foo: bar, woo: zoo
```

`level.Level(severity)` lets events of that severity and every more severe one
through; `level.All` and `level.None` let everything or nothing through.
The configuration functions return the logger's error when it rejects the
configuration, e.g. an unknown handler.

Templates use Erlang's [`io:format`](https://www.erlang.org/doc/apps/stdlib/io.html#fwrite/1)
syntax: `~s` for a `String`, `~p` for any other value. A template that does not
match its arguments logs a `FORMAT ERROR` message instead of crashing.

## Things to know

* Gleam do not support configuration files at the moment. To load a custom Erlang config file use the following
  command: `ERL_FLAGS='-config <config_file>' gleam run`
    * Please read the [logger documentation](https://www.erlang.org/doc/man/logger.html) to know more about
      configuration files

## Quick start

```sh
gleam run   # Run the project
gleam test  # Run the tests
gleam shell # Run an Erlang shell
```

## Releasing

Commits on `master` follow [Conventional Commits](https://www.conventionalcommits.org/).
On every push to `master`, [release-please](https://github.com/googleapis/release-please)
opens or updates a release pull request that bumps `gleam.toml` and `CHANGELOG.md`.
Merging it tags the version, creates the GitHub release and publishes the package to Hex.

## Installation

This package can be added to your Gleam project:

```sh
gleam add glog
```

and its documentation can be found at <https://hexdocs.pm/glog>.
