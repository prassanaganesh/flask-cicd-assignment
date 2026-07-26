# Student Registration System

A simple **Flask** web application to manage student records with **MongoDB** as the backend database. Users can **add, view, update, and delete** student details.

---

## Features

* List all students on the home page
* Add a new student
* Update existing student details
* Delete a student with confirmation
* Simple and responsive UI using Bootstrap

---

## Tech Stack

* **Backend:** Python, Flask
* **Database:** MongoDB (via Flask-PyMongo)
* **Frontend:** HTML, Jinja2 templates, Bootstrap 5
* **Environment Variables:** Managed via `.env` file

---



# Flask CI/CD Assignment

## Project Overview

This project demonstrates Continuous Integration and Continuous Deployment (CI/CD) implementation for a Flask application using:

- Jenkins Pipeline
- GitHub Actions
- Python
- Flask
- Pytest
- AWS EC2 (Deployment)
- GitHub

---
## The pipelines will work as follows:
Jenkins:
Push to main
   ↓
Checkout
   ↓
Install dependencies
   ↓
Run pytest
   ↓
Build/check application
   ↓
Deploy to AWS EC2 staging
   ↓
Email notification

---
GitHub Actions:
Push to main → Build and test only

Push to staging
   ↓
Build and test
   ↓
Deploy to EC2 staging

Create Git tag such as v1.0.0
   ↓
Build and test
   ↓
Deploy to EC2 production
---

# Technologies Used

- Python 3
- Flask
- Pytest
- Jenkins
- GitHub Actions
- Git
- AWS EC2
- Linux (Ubuntu)

---
## Setup Instructions

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd <repo-folder>
```

### 2. Create and activate a virtual environment

```bash
python -m venv venv
# Activate venv
# Windows:
venv\Scripts\activate
# Linux / Mac:
source venv/bin/activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

**`requirements.txt` example:**

```
Flask
Flask-PyMongo
python-dotenv
bson
```

### 4. Configure environment variables

Create a `.env` file in the project root:

```
MONGO_URI=<your-mongodb-connection-string>
SECRET_KEY=<your-secret-key>
```

### 5. Run the application

```bash
python app.py
```

Open your browser at: [http://localhost:8000](http://localhost:8000)

---

## Screenshots

**Home Page**
Lists all students with Edit/Delete buttons.
- <img width="1902" height="607" alt="image" src="https://github.com/user-attachments/assets/a58a6a6d-4978-4769-8074-232e4d31e69d" />


**Add Student**
Form to add a new student.
- <img width="1897" height="801" alt="image" src="https://github.com/user-attachments/assets/d65d25c3-ebb5-410a-adb1-e130ad7c5878" />


**Update Student**
Form pre-filled with student details.
<img width="1896" height="460" alt="image" src="https://github.com/user-attachments/assets/96ed3b77-b67b-4ae6-9662-17a60df03c64" />


<img width="1477" height="657" alt="image" src="https://github.com/user-attachments/assets/0649ebe7-eb96-47ff-abea-15f6723234f8" />

---

###Step 1: Install Docker on EC2

**Run on EC2:
```bash
sudo apt update
sudo apt install -y ca-certificates curl git
```
<img width="1485" height="622" alt="image" src="https://github.com/user-attachments/assets/b01b1fc0-3638-4971-93bd-b8afebca2799" />

**Install Docker from Ubuntu packages:

sudo apt install -y docker.io docker-compose-v2

Enable Docker:
```bash
sudo systemctl enable docker
sudo systemctl start docker
```


Add Ubuntu user to Docker group:
```bash
sudo usermod -aG docker ubuntu
```
Exit:

exit

Reconnect:
```bash
ssh -i ~/.ssh/flask-cicd-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```
Verify:
```bash
docker --version
docker compose version
docker ps
```
### Step 2: Install Docker on EC2

**Run on EC2:**
```bash
sudo apt update
sudo apt install -y ca-certificates curl git
```
**Install Docker from Ubuntu packages:**
```bash
sudo apt install -y docker.io docker-compose-v2
```
**Enable Docker:**
```bash
sudo systemctl enable docker
sudo systemctl start docker
```
Add Ubuntu user to Docker group:
```bash
sudo usermod -aG docker ubuntu
```
Exit:
```bash
exit
```
Reconnect:
```bash
ssh -i ~/.ssh/flask-cicd-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```
Verify:
```bash
docker --version
docker compose version
docker ps
```
<img width="1907" height="977" alt="image" src="https://github.com/user-attachments/assets/1c0b537e-ba46-49e2-99e1-0eb9ec9c9c58" />

<img width="1872" height="970" alt="image" src="https://github.com/user-attachments/assets/31446a94-0b83-4998-9751-9081917910f0" />

### Step 3: Create docker-compose.yml
```bash
nano docker-compose.yml
```
### Step 4: Test Docker Locally
```bash
Check Docker:
```bash
docker --version
docker compose version
```
Build:
```bash
docker compose build
```
Start:
```bash
docker compose up -d
```
Check logs:
```bash
docker compose ps
docker compose logs flask-app
```
Test the web page:
```bash
curl -I http://localhost:5000
http://localhost:5000
```

### Step 5: Create Deployment Directories
On EC2:
```bash
sudo mkdir -p /opt/flask-app/staging
sudo mkdir -p /opt/flask-app/production
sudo chown -R ubuntu:ubuntu /opt/flask-app
```
Verify:
```bash
ls -ld /opt/flask-app/*
```

### Step 6:Create the Jenkins Deployment Script
```bash
cd ~/assignments/flask-cicd-assignment
mkdir -p deploy
nano deploy/deploy.sh
```
```python
#!/usr/bin/env bash

set -euo pipefail

ENVIRONMENT="${1:-staging}"

case "$ENVIRONMENT" in
  staging)
    DEPLOY_DIR="/opt/flask-app/staging"
    APP_PORT="5000"
    PROJECT_NAME="flask-staging"
    ;;

  production)
    DEPLOY_DIR="/opt/flask-app/production"
    APP_PORT="5001"
    PROJECT_NAME="flask-production"
    ;;

  *)
    echo "Usage: $0 [staging|production]"
    exit 1
    ;;
esac

echo "Deploying Flask application to: $ENVIRONMENT"
echo "Deployment directory: $DEPLOY_DIR"
echo "Application port: $APP_PORT"

cd "$DEPLOY_DIR"

cat > docker-compose.override.yml <<EOF
services:
  flask-app:
    container_name: flask-${ENVIRONMENT}-app
    ports:
      - "${APP_PORT}:5000"

  mongodb:
    container_name: flask-${ENVIRONMENT}-mongodb

volumes:
  mongodb_data:
    name: flask_${ENVIRONMENT}_mongodb_data
EOF

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  down --remove-orphans || true

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  build --no-cache

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  up -d

echo "Waiting for application startup..."
sleep 15

docker compose \
  -p "$PROJECT_NAME" \
  -f docker-compose.yml \
  -f docker-compose.override.yml \
  ps

curl --fail --retry 10 --retry-delay 5 "http://localhost:${APP_PORT}/"

echo "Deployment to ${ENVIRONMENT} completed successfully."
```

# Jenkins CI/CD Pipeline

## Objective

The Jenkins pipeline automates the build, testing, and deployment process of the Flask application.

---

## Jenkins Pipeline Stages

1. Checkout Source Code
2. Install Python Dependencies
3. Build Application
4. Run Unit Tests using Pytest
5. Deploy Application to Staging Environment
6. Send Email Notification

---

## Build Trigger

The Jenkins pipeline is configured to trigger automatically whenever code is pushed to the **main** branch.

> If GitHub Webhook is unavailable in the managed Jenkins environment, **Poll SCM** (`H/5 * * * *`) can be used.

---

## Jenkinsfile

The Jenkins pipeline definition is available in:

```text
Jenkinsfile
```

---

## Deployment

The application is deployed automatically to the staging environment after all tests pass successfully.

---

## Email Notification

The Jenkins Email Extension Plugin is configured to send email notifications for:

- Successful Build
- Failed Build

---

# Jenkins Pipeline Screenshots

## 1. Jenkins Job Configuration
  <img width="1542" height="666" alt="image" src="https://github.com/user-attachments/assets/42a86016-2025-4d2a-a036-eae528e89101" />
  
  <img width="1902" height="916" alt="image" src="https://github.com/user-attachments/assets/94eeabd7-dc8f-4b73-a771-d58bf82192b9" />

---

## 2. Jenkins Pipeline Execution

<img width="1917" height="955" alt="image" src="https://github.com/user-attachments/assets/8ea662ce-e202-4d3a-ba06-315c2da46161" />

---

## 3. Jenkins Console Output

<img width="1905" height="872" alt="image" src="https://github.com/user-attachments/assets/6c305b0c-3dbd-4743-a5e1-88f1ed2aee69" />


---

## 4. Jenkins Test Results
<img width="1917" height="955" alt="image" src="https://github.com/user-attachments/assets/51533ddb-eda4-49c3-8d25-20cc72aec018" />
  
<img width="1907" height="960" alt="image" src="https://github.com/user-attachments/assets/1845b849-660b-45c4-adc1-38bc564b7f56" />

---

# GitHub Actions CI/CD Pipeline

## Objective

The GitHub Actions workflow automates build, testing, and deployment of the Flask application.

---

## Workflow File

The workflow configuration is located at:

```text
.github/workflows/flask-cicd.yml
```

---

## Workflow Triggers

### Main Branch

- Install Dependencies
- Run Tests
- Build Application

---

### Staging Branch

- Build
- Test
- Deploy to Staging Environment

---

### Production Release

Whenever a release tag (example: `v1.0.0`) is created:

- Build
- Test
- Deploy to Production

---

## GitHub Secrets

The workflow uses GitHub Secrets to securely store deployment credentials.

Example secrets:

| Secret | Purpose |
|---------|----------|
| EC2_HOST | EC2 Public IP |
| EC2_USER | SSH User |
| EC2_SSH_PRIVATE_KEY | EC2 Private Key |

---

# GitHub Actions Workflow Screenshots

## 1. Workflow Execution

  <img width="1206" height="671" alt="image" src="https://github.com/user-attachments/assets/08099e67-6726-4dbe-a69c-83f46cdb44ea" />

---

## 2. Staging Deployment

<img width="1912" height="916" alt="image" src="https://github.com/user-attachments/assets/aac3be97-6436-4882-bdf2-78113d610354" />

---

## 3. Production Deployment

 <img width="1887" height="885" alt="image" src="https://github.com/user-attachments/assets/798fb3dc-0124-40d3-9f97-64d6dec42ebf" />
---

## 4. Workflow Artifacts

<img width="1916" height="686" alt="image" src="https://github.com/user-attachments/assets/d4397367-38ee-46b2-baac-9fab23c8572e" />
---

# How to Run Locally

Clone the repository

```bash
git clone https://github.com/prassanaganesh/flask-cicd-assignment.git
```

Navigate into the project

```bash
cd flask-cicd-assignment
```

Create a virtual environment

```bash
python3 -m venv venv
```

Activate the virtual environment

### Linux

```bash
source venv/bin/activate
```

### Windows

```cmd
venv\Scripts\activate
```

Install dependencies

```bash
pip install -r requirements.txt
```

Run the application

```bash
python app.py
```

Run unit tests

```bash
pytest
```

---

# Deliverables

## Jenkins

- Jenkinsfile
- Automated Jenkins Pipeline
- Build Stage
- Test Stage
- Deploy Stage
- Email Notification
- Documentation
- Pipeline Screenshots
---

## GitHub Actions

- GitHub Actions Workflow
- Build Stage
- Test Stage
- Deploy to Staging
- Deploy to Production
- GitHub Secrets
- Documentation
- Workflow Screenshots


---

