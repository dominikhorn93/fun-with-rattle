# A Camunda 8 job worker in Rattle

This worker handles jobs of the type `rattle-hello`. It reads the variable `name` and completes the job with `greeting = "Hello, <name>, from Rattle!"`. The process in `process/rattle-hello.bpmn` has one service task of that type.

It uses [the library in `camunda/`](../camunda/README.md), which talks to the REST API of a Camunda 8 cluster in plain HTTP. So it needs a cluster without HTTPS and without authentication, such as a local one.

Rattle proves the worker memory safe. It doesn't prove that it speaks HTTP correctly.

## Trying it

1. Start a local cluster with only the engine and its API, without secondary storage or login:

   ```sh
   docker run -d --name fun-with-rattle-camunda -p 8088:8080 \
     -e SPRING_PROFILES_ACTIVE=broker \
     -e CAMUNDA_DATA_SECONDARYSTORAGE_TYPE=none \
     -e CAMUNDA_SECURITY_AUTHENTICATION_UNPROTECTEDAPI=true \
     -e CAMUNDA_SECURITY_AUTHORIZATIONS_ENABLED=false \
     camunda/camunda:8.10.7
   ```

2. Deploy the process from the Mac:

   ```sh
   curl -X POST http://localhost:8088/v2/deployments -F resources=@camunda_worker/process/rattle-hello.bpmn
   ```

3. Run the worker in the dev container. It takes the address of the REST API, which is `localhost:8080` by default:

   ```sh
   bazel run //camunda_worker -- host.docker.internal:8088
   ```

4. Start an instance, which waits until the worker has completed it:

   ```sh
   curl -X POST http://localhost:8088/v2/process-instances -H 'Content-Type: application/json' \
     -d '{"processDefinitionId":"rattle-hello","variables":{"name":"Rattle"},"awaitCompletion":true,"fetchVariables":["greeting"]}'
   ```

The answer has `"greeting":"Hello, Rattle, from Rattle!"` in its variables, and the worker prints the job that it completed.

## How it works

`src/main.rt` hands the function `greet` to a `JobWorker` for the type `rattle-hello`, which fetches only the variable `name`. The worker loops over two calls of the REST API:

- `POST /v2/jobs/activation` activates up to 8 jobs, waiting up to 20 seconds for one.
- `POST /v2/jobs/{jobKey}/completion` completes each with the variables that `greet` returns.
