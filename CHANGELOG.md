# Changelog

## [2.0.0](https://github.com/defgenx/glog/compare/v1.0.0...v2.0.0) (2026-12-01)


### ⚠ BREAKING CHANGES

* **config:** ConfigLevel's `Level` constructor now takes a Level, the configuration functions return a Result, the level phantom types are removed, and Gleam >= 1.14 is required.

### Bug Fixes

* **config:** make logger configuration work and automate releases ([#4](https://github.com/defgenx/glog/issues/4)) ([4f2db50](https://github.com/defgenx/glog/commit/4f2db50f02a6f5ab97069ff177ad5b33a5799c47))

## [1.0.0](https://github.com/defgenx/glog/compare/v0.3.0...v1.0.0) (2026-12-01)


### ⚠ BREAKING CHANGES

* **config:** ConfigLevel's `Level` constructor now takes a Level, the configuration functions return a Result, the level phantom types are removed, and Gleam >= 1.14 is required.

### Bug Fixes

* **config:** make logger configuration work and automate releases ([#4](https://github.com/defgenx/glog/issues/4)) ([4f2db50](https://github.com/defgenx/glog/commit/4f2db50f02a6f5ab97069ff177ad5b33a5799c47))
* update CHANGELOG ([6b4a0e7](https://github.com/defgenx/glog/commit/6b4a0e76ffed489f24699ab55776148a9ef64ea2))

## v0.3.0 - 2024-04-12

* chore(deps): bump Gleam major stable and deps.
* fix(import): delete unused library

## v0.2.2 - 2023-01-07

* fix(config): delete unused config struct and methods

## v0.2.1 - 2022-11-28

* fix(main): delete main function
* fix(documentation): fix not generated information

## v0.2.0 - 2022-11-28

* feat(api): adding add_* functions
* feat(tests): add some unit tests and helper functions
* feat(documentation): add comments and documentation

## v0.1.0 - 2022-11-25

* feat(logger): first basic working implementation
