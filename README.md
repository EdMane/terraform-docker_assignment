# Terraform + Docker CI/CD Pipeline

A Flask app behind an Nginx reverse proxy, deployed to local Docker with Terraform and automated with GitHub Actions.

## How It Works

- **Nginx** (`my-nginx`) is the only exposed container, on `127.0.0.1:8080`.
- **Flask** (`flask`) is private and reachable only through Nginx over the `app_net` network.
- **GitHub Actions** runs on every push to `main`: builds the Flask image, deploys it with `terraform apply`, tests `/health`, then runs `terraform destroy`.

## Project Structure

```
.github/workflows/ci_trigger.yml   # CI/CD workflow
terraform/
├── main.tf                        # network, images, containers
├── app/                           # Flask app + Dockerfile
└── nginx/default.conf             # reverse-proxy config
```

## Deploy

```bash
cd terraform
terraform init
terraform apply
```

## Test

```bash
docker ps                             # both containers running
curl http://localhost:8080/health     # {"status":"ok"}
curl http://localhost:5000/health     # fails: Flask is private
```

## Destroy

```bash
terraform destroy
```