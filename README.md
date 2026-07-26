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

## Project Structure

```
project/
│
├── templates/
│   ├── base.html
│   ├── index.html
│   ├── add_student.html
│   ├── update_student.html
│
├── app.py
├── requirements.txt
└── .env
```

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

###Step 5.5: Install Docker on EC2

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
### Step 5.5: Install Docker on EC2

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


<img width="1217" height="246" alt="image" src="https://github.com/user-attachments/assets/6a896100-e5dd-4229-90df-af26278997d0" />




<img width="1887" height="885" alt="image" src="https://github.com/user-attachments/assets/5cf6385e-9ce4-4609-91a0-d318cec2a501" />
