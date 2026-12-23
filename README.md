# fun-with-rattle

Experiments with [Rattle](https://github.com/anthropics/rattle), the new programming language from Anthropic.

This repo is where we try out what Rattle can do: small programs, ideas and experiments to get to know the language.

## Layout

| Path | Contents |
|---|---|
| `hello/` | A first program in Rattle's Rust dialect |
| `camunda/` | [A library for Camunda 8 job workers](camunda/README.md), over the REST API |
| `camunda_worker/` | [A Camunda 8 job worker](camunda_worker/README.md) that uses it |
| `third_party/rattle/` | Rattle's repository as a git submodule, pinned to one commit |
| `.devcontainer/` | An x86-64 Linux container with Bazel, gcc and rustup |
| `scripts/bootstrap-rattle.sh` | Builds Rattle's compiler from source |
| `.claude/skills/` | The `rattle` and `antt` skills from Rattle's repository, for Claude |

Each program is a Bazel package with a `BUILD.bazel` and its code in `src/main.rt`, as in [Rattle's guide](third_party/rattle/rattle/docs/GUIDE.md). A library has its code in `src/lib.rt` instead, as `camunda/` does.

## Setup

Rattle runs only on x86-64 Linux with AVX2, and there is no prebuilt compiler, so we build it once from source.

1. Clone with the submodule: `git clone --recurse-submodules git@github.com:dominikhorn93/fun-with-rattle.git`. In an existing clone, run `git submodule update --init`.
2. Open the repo in the dev container, locally with Docker or in GitHub Codespaces. On an Apple silicon Mac, Docker Desktop runs it through Rosetta, so give Docker at least 32 GB of memory under Settings > Resources.
3. In the container, run `scripts/bootstrap-rattle.sh`. It builds the compiler as `third_party/rattle/rattle/build/rattle`, which takes four to six hours on 12 cores and can be silent for an hour. You only do this once, since the compiler stays in the submodule's folder.

## Running a program

```sh
bazel run //hello
```

Building a program also proves it, and the first build checks Rattle's logic and standard library, which takes about five minutes. Programs in the Rust dialect, with `#![dialect(Rust)]` as their first line, are proved safe without contracts, but they may still panic.

To start a new program, copy `hello/` and rename the target in its `BUILD.bazel`. For faster iteration, `bazel run //PACKAGE:NAME.dev` rechecks only what changed. See [Rattle's guide](third_party/rattle/rattle/docs/GUIDE.md) for contracts and proofs.

## Credits

Rattle, and the skills in `.claude/skills/`, are by Anthropic PBC under the [Apache License 2.0](third_party/rattle/LICENSE).
