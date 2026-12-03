
# DevOps SI Integration Platform — Multi-Container Architecture & CI/CD Pipeline



![Docker](https://img.shields.io/badge/Docker-24%2B-2496ED?logo=docker&logoColor=white)

![Docker Compose](https://img.shields.io/badge/Docker_Compose-v2-2496ED?logo=docker&logoColor=white)

![MongoDB](https://img.shields.io/badge/MongoDB-7.0-47A248?logo=mongodb&logoColor=white)

![Nginx](https://img.shields.io/badge/Nginx-1.27--alpine-009639?logo=nginx&logoColor=white)

![Jenkins](https://img.shields.io/badge/Jenkins-LTS_JDK17-D24939?logo=jenkins&logoColor=white)



A containerized, reproducible, and automated Information System (IS) platform integrating **Docker**, **MongoDB**, **Nginx**, **Git (GitFlow)**, and **Jenkins CI/CD**.  

Originally engineered as part of the *Information Systems Integration* curriculum (ISG Tunis), this platform demonstrates end-to-end infrastructure-as-code, data persistence, zero-credential client data exposure, and automated container-based continuous deployment.



---



## Architecture Overview



All services operate within an isolated bridge network (`bis_network`), communicating internally via Docker DNS resolution while exposing conflict-free host ports:



```text

                       Private Git Repository

                    (develop -> release on main)

                                  |

                                  v

                    +---------------------------+

                    |    Jenkins (si_jenkins)   |

                    |  Ports: 8080 / 50000      |

                    |  2 Persistent Volumes     |

                    +-------------+-------------+

                                  | Docker CLI (/var/run/docker.sock)

          +-----------------------+-----------------------+

          |                       |                       |

          v                       v                       v

  +---------------+       +---------------+       +-------------------+

  |   MongoDB     |       |   Nginx 1     |       |   Nginx 2 & CD    |

  | (si_mongodb)  |       | (si_nginx_1)  |       | (si_nginx_2 / cd) |

  | Port: 27017   |       | 8081 / 8441   |       | 8082 & 8083       |

  +-------+-------+       +-------+-------+       +---------+---------+

          |                       |                         |

          +-----------------------+-------------------------+

                       Docker Network: bis_network

```



### Service Matrix



| Component | Container Name | Pinned Image | Host -> Container Ports | Persistence & Role |

| :--- | :--- | :--- | :--- | :--- |

| **Database** | `si_mongodb` | `mongo:7.0` | `127.0.0.1:27017 -> 27017` | Stores the `restaurants` collection (3,772 documents). Volume: `si_mongodb_data`. |

| **Web Frontend 1** | `si_nginx_1` | `nginx:1.27-alpine` | `8081 -> 80`, `8441 -> 443` | Interactive restaurant directory UI (Instance 1). |

| **Web Frontend 2** | `si_nginx_2` | `nginx:1.27-alpine` | `8082 -> 80`, `8442 -> 443` | Interactive restaurant directory UI (Instance 2). |

| **CI/CD Engine** | `si_jenkins` | `integration-si-jenkins:lts-jdk17` | `127.0.0.1:8080 -> 8080`, `50000 -> 50000` | Automated build & deployment. Volumes: `si_jenkins_home` (data) & `si_jenkins_config` (config). |

| **CD Target Web** | `si_nginx_cd_<N>` | `integration-si-nginx-cd:<N>` | `8083 -> 80`, `8443 -> 443` | Ephemeral immutable Nginx container spawned by Jenkins on every validated `develop` build. |



---



## Repository Structure



```text

devops-si-integration-platform/

├── compose.yaml                  # Single source of truth for core services, network & volumes

├── .env.example                  # Environment variables template (secrets excluded from Git)

├── .gitignore                    # Protects local .env and temporary files

├── docker/

│   ├── jenkins/

│   │   └── Dockerfile            # Custom Jenkins LTS image bundled with Docker CLI 27.5.1

│   └── nginx/

│       ├── Dockerfile.release    # Immutable release image built by Jenkins CD

│       ├── site-1/html/          # Web application assets & static JSON dataset (Instance 1 & CD)

│       └── site-2/html/          # Web application assets & static JSON dataset (Instance 2)

├── jenkins/

│   └── Jenkinsfile               # Declarative 4-stage CI/CD pipeline

├── scripts/

│   ├── setup-infra.ps1 / .sh     # Idempotent creation of bis_network and persistent volumes

│   ├── start.ps1 / .sh           # One-command platform startup

│   ├── stop.ps1 / .sh            # Graceful shutdown preserving persistent volumes

│   ├── import-restaurants.ps1/.sh# Automated NDJSON dataset ingestion via mongoimport

│   ├── export-web-data.ps1 / .sh # Controlled mongoexport pipeline to static JSON

│   ├── deploy-nginx.sh           # CD rollout script provisioning new Nginx containers

│   └── verify.ps1 / .sh          # 7-point automated end-to-end integration test suite

└── data/

    ├── README.md                 # Dataset schema and format documentation

    └── restaurants.zip           # Source dataset (3,772 restaurant records)

```



---



## Prerequisites



- **OS:** Windows 10/11 (Docker Desktop with Linux containers) or Linux (Docker Engine).

- **Tools:** Docker `>= 24.x`, Docker Compose `v2+`, Git `>= 2.x`.

- **Available Host Ports:** `8080`, `50000`, `27017`, `8081`, `8441`, `8082`, `8442`, `8083`, `8443`.



---



## Quick Start



### 1. Clone & Configure Environment

```bash

git clone https://github.com/MedAminX/devops-si-integration-platform.git

cd devops-si-integration-platform

git checkout develop

```



Create your local `.env` file from the template and set a strong MongoDB root password:

```powershell

Copy-Item .env.example .env

```



### 2. Provision Infrastructure & Start Services

```powershell

# Windows (PowerShell)

powershell -ExecutionPolicy Bypass -File .\scripts\start.ps1



# Linux / macOS (Bash)

bash ./scripts/start.sh

```



### 3. Ingest Data & Generate Web Dataset

```powershell

# Import 3,772 records from data/restaurants.zip into MongoDB

powershell -ExecutionPolicy Bypass -File .\scripts\import-restaurants.ps1



# Export sanitized JSON dataset for Nginx frontends

powershell -ExecutionPolicy Bypass -File .\scripts\export-web-data.ps1

```



### 4. Run End-to-End Integration Tests

```powershell

powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1

```



### 5. Graceful Shutdown

```powershell

powershell -ExecutionPolicy Bypass -File .\scripts\stop.ps1

```



---



## Engineering & Security Highlights



- **Zero-Credential Frontend Architecture:** Browser clients never connect directly to MongoDB. A controlled `mongoexport` pipeline extracts non-sensitive fields into a static `restaurants-data.json` artifact served over HTTP by Nginx.

- **Deterministic Builds:** All base images use pinned versions (`mongo:7.0`, `nginx:1.27-alpine`, `jenkins/jenkins:lts-jdk17`) instead of mutable `latest` tags.

- **Immutable Container Rollouts (CI/CD):** Rather than mutating running containers in place, the Jenkins pipeline (`jenkins/Jenkinsfile`) builds a versioned image (`integration-si-nginx-cd:<BUILD_NUMBER>`) and provisions a fresh container (`si_nginx_cd_<BUILD_NUMBER>`) attached to `bis_network`.

- **Port Conflict Isolation & TLS Note:** Internal container ports `80` and `443` are preserved across all Nginx instances while mapped to distinct host ports (`8081/8441`, `8082/8442`, `8083/8443`). Because self-signed/CA TLS certificates are outside the scope of this deployment, HTTP is the active validated transport protocol.

- **Secrets Hygiene:** Database credentials and GitHub Personal Access Tokens are strictly isolated via `.env` (git-ignored) and Jenkins Credentials Manager.



---



## Troubleshooting



| Symptom | Root Cause | Resolution |

| :--- | :--- | :--- |

| `Cannot connect to the Docker daemon` | Docker Desktop is stopped or in Windows containers mode | Start Docker Desktop and switch to **Linux containers**. |

| `HTTP 503` on `localhost:8080` after restart | Jenkins JVM and plugins are still initializing | Wait 25–30 seconds after `docker compose restart jenkins`. |

| Port binding conflict on `8080–8083` or `27017` | Another local service occupies the port | Inspect active listeners via `Get-NetTCPConnection -LocalPort <port>`. |
