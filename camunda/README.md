# A Camunda 8 library for Rattle

This library is for writing Camunda 8 job workers in Rattle. It has a client for the cluster's REST API and a job worker on top of it. [`camunda_worker/`](../camunda_worker/README.md) shows it in use. We tried it against Camunda 8.10.7.

```rust
#![dialect(Rust)]

use camunda::{Client, Job, JobError, JobWorker, Json, Variables};

fn main() {
    JobWorker::new(Client::new("localhost:8080"), "greet")
        .fetch_variables(&["name"])
        .run(greet);
}

fn greet(job: &Job) -> Result<Variables, JobError> {
    match job.variable("name").and_then(Json::as_str) {
        Some(name) => Ok(Variables::new().set("greeting", format!("Hello, {name}!"))),
        None => Err(JobError::bpmn("no-name", "the job has no variable name")),
    }
}
```

A program that uses it depends on `//camunda`:

```
rattle_binary(
    name = "my_worker",
    deps = [
        "//camunda",
        "@rattle//library/std",
    ],
)
```

## What it has

| Item | What it does |
|---|---|
| `JobWorker` | Activates jobs of one type and hands each to a function. It completes the job with the variables that the function returns, or fails it or throws a BPMN error. `run` does this for as long as the program runs, and `poll` activates once and returns how many jobs it handled. |
| `JobError` | `JobError::fail(message)` fails the job with one retry less, and `JobError::bpmn(code, message)` throws a BPMN error. |
| `Variables` | The variables to complete a job with. `set(name, value)` takes strings, booleans, integers and any `Json`. |
| `Job` | An activated job with its key, type, retries and process. `variable(name)` and `header(name)` read its variables and the task's headers. |
| `Client` | The calls of the REST API: `activate_jobs`, `complete_job`, `fail_job` and `throw_error` |
| `ActivateJobs` | What an activation asks for |
| `json` | A JSON parser and writer: `json::parse`, `Json::to_json` and `json::quote` |
| `http` | `http::post_json`, a POST by HTTP/1.0 |

A `JobWorker`'s methods set how it activates jobs:

| Method | What it sets | Default |
|---|---|---|
| `name` | The worker's name, which the cluster shows | `rattle` |
| `timeout` | How long a job stays this worker's | 5 minutes |
| `max_jobs` | How many jobs one activation takes at most | 8 |
| `request_timeout` | How long an activation waits for a job | 20 seconds |
| `fetch_variables` | The variables to fetch | All of them |
| `with_lease` | Activates jobs with a lease | Off |

The worker handles jobs one at a time, in the thread that calls `run`. After an activation fails, it prints the error and tries again two seconds later. If the cluster refuses a job's result, the worker prints that too, and the cluster hands the job out again after its timeout.

With a lease, the cluster refuses a call about a job that has meanwhile gone to another worker. A job that was activated with a lease only goes to workers that use leases, so either all workers of a type should use them or none.

## Limits

- **Plain HTTP:** Rattle's library has no TLS, so the library needs a cluster without HTTPS and without authentication, such as a local one. Camunda SaaS doesn't work.
- **No gRPC:** The Java and Go clients use gRPC, which needs HTTP/2 and protobuf. Rattle has no libraries for those, so this one uses the REST API.
- **One connection per call:** Each call opens a new connection and sends HTTP/1.0, so the answer has no chunks and ends when the cluster closes the connection. A cluster that stops answering without closing it keeps the worker waiting.
- **Numbers as text:** A number keeps its text, so it passes through unchanged. `Json::as_i64` reads an integer, and nothing reads a float yet.
- **What is proved:** Rattle proves the library memory safe. It doesn't prove that it speaks HTTP or JSON correctly, which only the tests check.

## Tests

```sh
bazel test //camunda:camunda_test
```

The 15 tests cover the JSON parser and writer, reading HTTP answers, the requests and reading activated jobs. They need no cluster.
