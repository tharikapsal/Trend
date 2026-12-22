Trendify – DevOps Application Deployment

Project Overview

Trendify is a React-based shopping application provided as a pre-built production bundle. This project focuses on deploying the application using DevOps tools and practices.

Application Details

- Application: Trendify
- Web server: Nginx
- Containerization: Docker
- Application port: 3000
- Deployment type: Static production build

Project Structure

Trend/
├── dist/
├── screenshots/
├── Dockerfile
├── nginx.conf
├── .dockerignore
└── README.md

Docker Configuration

The application is containerized using Docker and served through Nginx.

The Dockerfile:

- Uses "nginx:alpine" as the base image.
- Copies production files from "dist/".
- Copies the custom Nginx configuration.
- Exposes port 3000.

Run the Application Locally

Build the Docker image:

docker build -t trendify-app:v1 .

Run the container:

docker run -d --name trendify-app -p 3000:3000 trendify-app:v1

Open the application:

http://localhost:3000

Docker Hub

Docker Hub repository:

https://hub.docker.com/r/tharikapsal/trendify-app

Published image:

tharikapsal/trendify-app:v1

Pull the image:

docker pull tharikapsal/trendify-app:v1

Screenshots

The "screenshots/" directory contains evidence of the completed stages:

1. Docker image build.
2. Trendify application running locally.
3. Docker Hub repository.
4. Successful Docker image push.

DevOps Technologies

- Git and GitHub
- Docker
- Nginx
- Docker Hub
- Terraform (planned)
- AWS (planned)
- Kubernetes (planned)
- Jenkins CI/CD (planned)
- Monitoring (planned)

Project Status

Completed

- Dockerfile configuration.
- Custom Nginx configuration.
- Local Docker image build.
- Local application deployment on port 3000.
- Docker Hub repository creation.
- Docker image push.
- GitHub version control and screenshot uploads.

Pending

- Terraform infrastructure provisioning.
- AWS infrastructure setup.
- Kubernetes deployment.
- Jenkins CI/CD pipeline.
- GitHub webhook integration.
- Monitoring configuration.

Important Note

This repository contains pre-built production files in the "dist/" directory. The original React source code and "package.json" are not included.

This project is intended for DevOps deployment and automation practice.