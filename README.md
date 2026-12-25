# Vault Awaiter Docker image

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE.md)
[![Docker Base Image](https://img.shields.io/badge/Base%20Image-alpine%2Fcurl-blue?style=flat-square&logo=docker)](https://hub.docker.com/r/alpine/curl)
[![Shell](https://img.shields.io/badge/Shell-POSIX%20sh-lightgrey?style=flat-square&logo=gnubash)]()
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-Compatible-blue?style=flat-square&logo=docker)](https://docs.docker.com/compose/)
[![HashiCorp Vault](https://img.shields.io/badge/HashiCorp-Vault-yellow?style=flat-square&logo=vault)](https://www.hashicorp.com/products/vault)

A lightweight Docker image that waits for HashiCorp Vault to become ready.

<img src="images/TerminalScreenshot.png" alt="Terminal screenshot" style="width:100%; display: block; margin: auto;">

This image is useful when you need to delay the startup of Docker Compose services until Vault is ready to provide secrets and handle requests.

**Important:** This is a startup synchronization mechanism, not a runtime availability monitor. Applications must still be able to handle subsequent Vault state transitions and temporary connectivity issues.

> [!NOTE]  
> This Docker image is not currently published to Docker Hub or another container registry. You'll need to build it yourself.

### How does it work?

The Vault Awaiter:
- Periodically polls Vault's health API endpoint.
- Evaluates the returned HTTP status code to determine whether Vault is ready.
- Exits with code `0` when Vault reaches an accepted ready state.
- Exits with code `1` if Vault fails to become ready within the configured timeout or reports a fatal status.

**Hint:** Vault's health API is intentionally accessible without authentication, making it suitable for this type of readiness check. However, its public availability can be subject to configurable restrictions.

Other services in the same Docker Compose stack can use the Awaiter's termination status through the `depends_on` condition `service_completed_successfully`.

### How to use

At a glance:
```yaml
services:
  vault-awaiter:
    image: vault-awaiter:1.0.0
    environment:
      VAULT_ADDR: http://vault:8200
      TIMEOUT: 300
    restart: "no"

  my-app:
    image: my-app:latest
    depends_on:
      vault-awaiter:
        condition: service_completed_successfully
```
Take a note the Vault is not a part of the provided Compose stack (it is **supposed** to run separately in a separate one or somewhere else).

**Prerequisites:**
- Docker installed.
- Docker Compose installed.
- Vault Awaiter image already built (see "How to build" below).

**Steps:**
- Docker way:
  - Review declared environment variables' values in [`docker-test.sh`](docker-test.sh) scipt and run it.
- Docker Compose way:
  - Review declared environment variables' values in [`compose.yml`](compose.yml)
  - Run [`compose-test.sh`](compose-test.sh) script.

**Environment variables**  

The image supports the following environment variables:

|Variable|Default|Description|
| :--- | :--- | :--- |
|`VAULT_ADDR`|`http://vault:8200`|Vault address, including the port number.|
|`VAULT_ENDPOINT`|`/v1/sys/health`|Vault health API endpoint. Can include query parameters to customize health-check behavior.|
|`INTERVAL`|`3`|Interval between health-check attempts, in seconds.|
|`TIMEOUT`|`300`|Maximum time to wait for Vault readiness, in seconds.|

For example, `VAULT_ENDPOINT` can be set to `/v1/sys/health?standbyok=true` to customize standby health-check behavior.

Refer to the [official Vault Health API documentation](https://developer.hashicorp.com/vault/api-docs/system/health) for available parameters.

### How to build

Prerequisites:
- Docker installed.

Steps:
- Clone this repository.
- Review the project version and metadata in [`version.sh`](version.sh) script.
- Run [`docker-build.sh`](docker-build.sh) script.

The resulting image will be available locally.  
You can re-tag and push it to your Docker registry later if you like.

### Vault health status handling

|HTTP status|Description|Action|
| :--- | :--- | :--- |
|200|Initialized, unsealed and active|Ready|
|429|Unsealed standby|Ready|
|472|Disaster Recovery secondary|Wait|
|473|Performance standby|Ready|
|474|Standby cannot connect to active node|Wait|
|501|Vault not initialized|Wait|
|503|Vault sealed|Wait|
|530|Vault node removed|Fail|

See the [official Vault Health API documentation](https://developer.hashicorp.com/vault/api-docs/system/health) for details.

### Project files

The project consists of:
- [`vault-awaiter.sh`](vault-awaiter.sh) - Main readiness-check script.
- [`version.sh`](version.sh) - Shared project version and build metadata.
- [`Dockerfile`](Dockerfile) - Dockerfile with steps to build the resulting image.
- [`docker-build.sh`](docker-build.sh) - Docker image build script.
- [`docker-test.sh`](docker-test.sh) - Script to test the resulting Docker image.
- [`compose.yml`](compose.yml) - Example Docker Compose stack configuration.
- [`compose-test.sh`](compose-test.sh) - Script to run the example Compose stack.

### Possible improvements

It would be "nice to have":
- [ ] A configurable `READY_STATUSES` environment variable to support different readiness policies (strict active-node checks or more permissive HA configurations) without rebuilding the image.

### SBOM (Software Bill of Materials) / Supply Chain

Dependencies:
- `alpine/curl` Docker image as base

Related technologies/projects:
- Alpine linux
- Bourne Shell
- cUrl
- Docker (including Compose)
- HashiCorp Vault

### Contributing

![Portfolio](https://img.shields.io/badge/Status-Portfolio-lightgrey?style=flat-square)

This project is currently in a **"Portfolio"** state, so pull requests (PRs) are not actively solicited.  
Though bug reports and suggestions are still welcome.

### Useful links

Take a look at:
- [HashiCorp Vault - Health API](https://developer.hashicorp.com/vault/api-docs/system/health)
- [Docker Compose - Control startup and shutdown order](https://docs.docker.com/compose/how-tos/startup-order/)
