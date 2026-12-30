# 🚀 CI/CD Pipeline with Automated Docker Security Scanning and Kubernetes Deployment

<p align="center">

  **A Security-First DevOps Automation Project**

  *Building, scanning, and deploying containerized applications with confidence.*

</p>

---

## 📌 1. Project Overview

This project demonstrates the implementation of a **secure and automated CI/CD pipeline** using Jenkins, Docker, Trivy, Docker Hub, and Kubernetes.

The pipeline automates the complete application delivery process, from source code retrieval and Docker image creation to vulnerability assessment and Kubernetes deployment.

A security gate is integrated into the pipeline to ensure that only images passing the defined vulnerability checks are eligible for deployment.

**🎯 Primary Objective:** Automate application deployment while preventing Docker images containing HIGH or CRITICAL security vulnerabilities from reaching the Kubernetes environment.

## 🛠️ 2. Technologies & Tools

| Technology | Purpose |
|---|---|
| 🐍 Python & Flask | Application development |
| 🐳 Docker | Application containerization |
| ⚙️ Jenkins | CI/CD pipeline automation |
| 🔍 Trivy | Container vulnerability scanning |
| 📦 Docker Hub | Container image registry |
| ☸️ Kubernetes | Container orchestration |
| 🖥️ Minikube | Local Kubernetes environment |
| 🌐 Git & GitHub | Source code management |

## 🏗️ 3. CI/CD Architecture

The following workflow represents the automated application delivery process:

```text
       GitHub Repository
               |
               ▼
        Jenkins Checkout
               |
               ▼
       Docker Image Build
               |
               ▼
       Trivy Security Scan
               |
          ┌────┴────┐
          |         |
        PASS       FAIL
          |         |
          ▼         ▼
     Docker Hub   Pipeline
        Push       Failed
          |
          ▼
  Kubernetes Deployment
          |
          ▼
   Application Running
```

🔐 **Security Enforcement:** The pipeline proceeds to image publishing and deployment only when the Trivy scan passes.

## 📂 4. Project Structure

```text
cicd-docker-security-kubernetes/
│
├── app.py
├── requirements.txt
├── Dockerfile
├── Jenkinsfile
├── README.md
│
├── k8s/
│   ├── deployment.yaml
│   └── service.yaml
│
├── trivy-report-clean-build8.txt
└── trivy-report-vulnerable-build7.txt
```

## 🔄 5. CI/CD Pipeline Workflow

The Jenkins pipeline consists of the following stages:

### Stage 1: Source Code Checkout 📥
- Retrieves the latest application source code from GitHub.
- Checks out the configured `main` branch.

### Stage 2: Docker Image Build 🐳
- Builds a Docker image using the project Dockerfile.
- Assigns a unique build-number-based image tag.

### Stage 3: Security Vulnerability Scanning 🔍
- Scans the Docker image using Trivy.
- Checks for HIGH and CRITICAL vulnerabilities.
- Generates a vulnerability report.
- Fails the pipeline if either severity is detected.

### Stage 4: Docker Hub Push 📦
- Authenticates securely using Jenkins credentials.
- Pushes the verified Docker image to Docker Hub.
- This stage runs only after a successful security scan.

### Stage 5: Kubernetes Deployment ☸️
- Retrieves the pushed image digest.
- Deploys the exact image that passed the security scan.
- Applies Kubernetes Deployment and Service configurations.
- Verifies deployment completion using rollout status.

## 🔐 6. Docker Security Gate Configuration

Trivy is configured to detect HIGH and CRITICAL vulnerabilities using the following command:

```bash
trivy image \
  --severity HIGH,CRITICAL \
  --exit-code 1 \
  --format table \
  --output trivy-report.txt \
  "$FULL_IMAGE"
```

**Security Configuration Explained:**

| Parameter | Description |
|---|---|
| `image` | Scans a Docker image |
| `--severity HIGH,CRITICAL` | Checks HIGH and CRITICAL vulnerabilities |
| `--exit-code 1` | Returns failure when matching vulnerabilities are detected |
| `--format table` | Generates a readable report |
| `--output` | Saves the scan report |

🛡️ This security gate prevents vulnerable images from proceeding to the Docker Hub push and Kubernetes deployment stages.

## 🧪 7. Security Testing & Validation

Two security scenarios were tested to validate the effectiveness of the pipeline.

### 🔴 Test Case 1: Intentionally Vulnerable Docker Image

To validate the security gate, an intentionally vulnerable GitPython dependency was introduced:

```text
Flask==3.1.0
GitPython==3.1.54
```

**Jenkins Build #7 — Scan Results**

| Security Metric | Result |
|---|---:|
| Total vulnerabilities | 17 |
| HIGH | 16 |
| CRITICAL | 1 |

**Observed Behaviour:**
- Trivy successfully detected the vulnerable dependency.
- The security scan returned exit code `1`.
- The Jenkins security scan stage failed.
- Docker Hub push was skipped.
- Kubernetes deployment was skipped.

<ins>Result:</ins> ✅ The security gate successfully blocked the vulnerable image.

📄 Evidence: `trivy-report-vulnerable-build7.txt`

### 🟢 Test Case 2: Secure Docker Image

The intentionally vulnerable GitPython dependency was removed from `requirements.txt`.

The final dependency configuration:

```text
Flask==3.1.0
```

**Jenkins Build #8 — Scan Results**

| Security Metric | Result |
|---|---:|
| HIGH vulnerabilities | 0 |
| CRITICAL vulnerabilities | 0 |

**Observed Behaviour:**
- Docker image built successfully.
- Trivy scan passed.
- Image was pushed successfully to Docker Hub.
- Kubernetes deployment completed successfully.
- Application pods reached the Running state.

<ins>Result:</ins> ✅ The clean image successfully passed the security gate and was deployed.

📄 Evidence: `trivy-report-clean-build8.txt`

## ☸️ 8. Kubernetes Deployment & Verification

The Flask application is deployed to a local Kubernetes cluster using Minikube.

### Deployment Configuration

- **Deployment Name:** `flask-app`
- **Replicas:** 2
- **Container Port:** 5000
- **Service Name:** `flask-app-service`
- **Service Type:** NodePort
- **NodePort:** 30007

### Verification Commands

Check application pods:

```bash
minikube kubectl -- get pods -l app=flask-app
```

Check Kubernetes services:

```bash
minikube kubectl -- get services
```

Check deployment status:

```bash
minikube kubectl -- rollout status deployment/flask-app
```

**Verification Result:**

- ✅ Both application replicas reached `1/1 Running`.
- ✅ No pod restarts were observed.
- ✅ Kubernetes rollout completed successfully.
- ✅ Flask application was accessed successfully through the Minikube service.

## 🚀 9. Running the Application

### Prerequisites

Ensure the following tools are installed:

- Docker Desktop
- Jenkins
- Minikube
- kubectl
- Git

### Step 1: Start Minikube

```bash
minikube start --driver=docker
```

### Step 2: Access the Kubernetes Application

```bash
minikube service flask-app-service
```

This command opens the application service through the Minikube service tunnel.

### Step 3: Verify Application Response

Expected application response:

```text
Hello! CI/CD Pipeline with Docker, Trivy and Kubernetes is working!
```

## 📊 10. Final Project Results

| Project Component | Final Status |
|---|---|
| Flask application containerization | ✅ Completed |
| Jenkins pipeline configuration | ✅ Completed |
| Trivy security integration | ✅ Completed |
| Vulnerability detection testing | ✅ Passed |
| Security gate enforcement | ✅ Verified |
| Docker Hub image publishing | ✅ Completed |
| Kubernetes deployment | ✅ Completed |
| Application accessibility | ✅ Verified |

## 🎓 11. Key Learning Outcomes

Through this project, the following DevOps and security concepts were implemented:

- CI/CD pipeline creation and automation using Jenkins.
- Docker image creation and containerization.
- Container vulnerability scanning using Trivy.
- Implementation of automated security gates.
- Secure credential handling through Jenkins credentials.
- Docker image publishing to Docker Hub.
- Kubernetes Deployment and Service configuration.
- Deployment of an immutable image digest to ensure the scanned image is the deployed image.
- Validation of security controls through intentional vulnerability testing.

## 🏁 12. Conclusion

This project successfully demonstrates the integration of **DevSecOps principles into a CI/CD workflow**.

By incorporating Trivy vulnerability scanning into Jenkins, the pipeline ensures that Docker images containing HIGH or CRITICAL vulnerabilities are blocked before deployment.

The successful execution of both vulnerable and secure test scenarios validates the effectiveness of the implemented security gate.

The final application was successfully containerized, scanned, published to Docker Hub, and deployed to a Kubernetes environment using Minikube.

**🔐 Build Secure. 🚀 Deploy Confidently. ☸️ Automate Everything.**

---

<p align="center">

  **Developed as a DevOps Internship Project**

</p>