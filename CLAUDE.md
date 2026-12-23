# fun-with-rattle

Small experiments in Rattle. Each program or library is a Bazel package at the top level, like `hello/` or `camunda/`.

- Rattle's repository is the submodule in `third_party/rattle`. Paths in the `rattle` and `antt` skills start there, so `rattle/docs/GUIDE.md` is `third_party/rattle/rattle/docs/GUIDE.md`.
- Never edit `third_party/rattle`.
- Rattle runs only on x86-64 Linux. Run `bazel` in the dev container, after `scripts/bootstrap-rattle.sh` has built the compiler.
