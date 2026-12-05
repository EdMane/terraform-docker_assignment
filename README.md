# Terraform Docker Assignment – Option 1: Secure Web Application

## Selected Option

**Option 1: Secure Web Application (Nginx + Flask)**
Industry focus: application security and reverse proxies.

## Purpose

This project uses Terraform with the Docker provider to provision two containers on a user-defined Docker network:

- **`my-nginx`**: an Nginx reverse proxy. It is the only container exposed to the host, and it is bound to `127.0.0.1:8080` so that only the local machine can reach it. Its configuration (`nginx/default.conf`) is bind-mounted from the host as read-only.
- **`flask`**: a Flask application (served by Gunicorn as a non-root user) with `/` and `/health` endpoints. It has no published ports, so it is reachable only over the private network `app_net`.

Nginx forwards requests to Flask by container name (`proxy_pass http://flask:5000`). Docker's built-in DNS resolves the name on the custom network, so no IP addresses are hardcoded.

```
Host (127.0.0.1:8080) ──► my-nginx :80 ──► flask :5000
                          └──────── app_net ────────┘
```

## Project Structure

```
terraform-docker_assignment/
├── .gitignore
├── README.md
└── terraform/
    ├── main.tf               # network, images, containers
    ├── .terraform.lock.hcl   # pinned provider version
    ├── app/
    │   ├── app.py            # Flask app: / and /health
    │   ├── requirements.txt
    │   └── Dockerfile        # builds the Flask image
    └── nginx/
        └── default.conf      # reverse-proxy config (bind-mounted)
```

## Prerequisites

- Terraform
- Docker (running; `docker ps` should work without errors)

## Deploy

```bash
cd terraform
terraform init
terraform fmt
terraform validate
terraform plan      # Plan: 5 to add
terraform apply     # type "yes"
```

## Test

```bash
# Both containers are running; only Nginx is published (127.0.0.1:8080->80/tcp)
docker ps

# Both containers are attached to the custom network
docker network inspect app_net

# Required check: request reaches Flask through Nginx
curl http://localhost:8080/health     # {"status":"ok"}
curl -i http://localhost:8080/health  # "Server: nginx" header + Flask's JSON body
curl http://localhost:8080/           # {"message":"Hello from Flask behind Nginx"}

# Container name resolves over the custom network (no hardcoded IPs)
docker exec my-nginx getent hosts flask

# Flask received the proxied requests from Nginx
docker logs flask --tail 3

# Flask's port is private: this should fail (connection refused)
curl http://localhost:5000/health

# Flask runs as a non-root user
docker exec flask whoami              # appuser

# Infrastructure matches the configuration
terraform plan                        # No changes
```

## Destroy

```bash
terraform destroy   # type "yes"
docker ps -a        # containers removed
docker network ls   # app_net removed
```
