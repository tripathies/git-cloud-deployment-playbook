# Sample container workload

A minimal Node.js HTTP service used to demonstrate the path from source code to ACR and then AKS / Azure Container Apps.

## Endpoints

- GET / returns service name and revision information.
- GET /healthz returns a basic health response.
- GET /readyz returns a basic readiness response.

## Build and test locally

    npm test
    docker build -t git-cloud-deployment-sample:local .
    docker run --rm -p 8080:8080 git-cloud-deployment-sample:local
    curl http://localhost:8080/healthz

This sample has no secrets, database or external dependencies. Extend it with real application code, tests, telemetry, dependency scanning and appropriate health semantics before production use.
