# A Camunda 8 job worker in Rattle

This worker handles jobs of the type `rattle-hello`. It reads the variable `name` and completes the job with `greeting = "Hello, <name>, from Rattle!"`. The process in `process/rattle-hello.bpmn` has one service task of that type.

It uses the REST API of a Camunda 8 cluster, since gRPC would need HTTP/2 and protobuf libraries that Rattle doesn't have. Rattle's library has TCP but no TLS, so the worker speaks plain HTTP/1.0 and needs a cluster without HTTPS and without authentication, such as a local one. JSON is parsed by hand in `src/json.rt`, since Rattle has no crates.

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

The worker loops over two calls:

- `POST /v2/jobs/activation` activates up to one job, waiting up to 20 seconds for one.
- `POST /v2/jobs/{jobKey}/completion` completes it with the greeting, and with the job's `jobLeaseToken` when it has one.

Each call opens a new connection and sends HTTP/1.0, so the answer has no chunks and ends when the server closes the connection.
