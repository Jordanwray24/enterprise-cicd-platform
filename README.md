# Enterprise CI/CD Platform

## Overview

Enterprise CI/CD Platform is a production-style cloud deployment pipeline built on AWS using Terraform, ECS Fargate, Docker, and GitHub Actions.

The project demonstrates how modern DevOps teams automate containerized application deployments using Infrastructure as Code (IaC), secure CI/CD pipelines, and highly available cloud infrastructure.

This project was designed to simulate a real-world enterprise deployment workflow rather than simply hosting a basic web application.

---

# Architecture

```text

Developer Pushes Code to GitHub

                ↓

        GitHub Actions CI/CD

                ↓

      AWS OIDC Authentication

                ↓

        Docker Image Build

                ↓

         Amazon ECR Push

                ↓

      ECS Fargate Deployment

                ↓

      Application Load Balancer

                ↓

         CloudWatch Logging

                ↓

      Highly Available ServiceTechnologies Used

Cloud & Infrastructure

* AWS ECS Fargate
* AWS ECR
* AWS IAM
* AWS CloudWatch
* AWS Application Load Balancer
* AWS VPC
* AWS Security Groups
* AWS Route Tables
* AWS Internet Gateway

Infrastructure as Code

* Terraform

CI/CD & Automation

* GitHub Actions
* GitHub OIDC Federation

Containers

* Docker
* Docker Buildx

Application

* Node.js
* Express.js

⸻

Features

* Infrastructure fully provisioned using Terraform
* Containerized Node.js application
* ECS Fargate serverless container deployment
* Application Load Balancer integration
* Automated GitHub Actions deployment pipeline
* Secure AWS authentication using GitHub OIDC
* CloudWatch centralized logging
* Health check endpoint
* Production-style deployment workflow
* Public ALB endpoint
* Fully automated CI/CD process

⸻

CI/CD Workflow

On every push to the main branch:

1. GitHub Actions workflow starts
2. GitHub authenticates to AWS using OIDC
3. Docker image is built automatically
4. Image is pushed to Amazon ECR
5. ECS service deployment is triggered
6. Fargate launches updated containers
7. ALB routes traffic to healthy targets

⸻

Project Structure
enterprise-cicd-platform/

│

├── .github/

│   └── workflows/

│       └── deploy.yml

│

├── app/

│   ├── Dockerfile

│   ├── package.json

│   └── src/

│       └── server.js

│

├── infrastructure/

│   ├── main.tf

│   ├── variables.tf

│   ├── outputs.tf

│   └── provider.tf

│

└── README.mdAPI Endpoints

Root Endpoint
GET /
Response: {
  "message": "Enterprise CI/CD Platform is running",
  "status": "healthy",
  "service": "node-api",
  "version": "1.0.0"
}
Health Check Endpoint
GET /health
response: {

  "status": "ok"

}
Major Engineering Challenges Solved

Terraform Provider Git Contamination

Problem

Terraform provider binaries were accidentally committed to GitHub causing push failures due to GitHub file size limits.

Solution

* Added .terraform/ to .gitignore
* Removed tracked Terraform provider binaries
* Cleaned Git history before pushing

⸻

ECS Task Failures

Problem

ECS tasks continuously failed and containers would not stay running.

Solution

* Investigated ECS service events
* Used describe-services and describe-tasks
* Traced failures to container image architecture mismatch

⸻

ARM vs AMD64 Container Compatibility

Problem

Docker images built on Apple Silicon Macs were incompatible with ECS Fargate runtime expectations.

Solution

Rebuilt containers using: docker buildx build --platform linux/amd64
ALB 503 Errors

Problem

Application Load Balancer returned: 503 Service Temporarily Unavailable
Solution

* Investigated target group health
* Verified ECS task health
* Identified failing containers
* Resolved ECS deployment issues

⸻

GitHub Actions CI/CD Issues

Problem

Workflow execution failures due to invalid workflow configuration and missing triggers.

Solution

* Corrected workflow syntax
* Added valid on: push trigger
* Validated successful automated deployment

⸻

Secure AWS Authentication

Problem

Needed secure GitHub-to-AWS authentication without storing long-term AWS credentials.

Solution

Implemented:

* GitHub OIDC provider
* IAM role federation
* Temporary credential authentication

⸻

What This Project Demonstrates

This project demonstrates practical experience with:

* Infrastructure as Code
* Cloud networking
* CI/CD automation
* Container orchestration
* AWS cloud architecture
* Production troubleshooting
* Deployment automation
* DevOps engineering workflows
* Secure cloud authentication
* ECS Fargate deployments

⸻

Future Improvements

* Blue/Green deployments
* Auto Scaling
* Route53 custom domain
* HTTPS/TLS support
* Terraform remote state
* Multi-environment deployments
* Kubernetes migration
* Slack/Discord notifications
* Security scanning
* Monitoring dashboards

⸻

Author

Jordan Wray

GitHub: https://github.com/Jordanwray24
