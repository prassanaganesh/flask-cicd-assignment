pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        PYTHON_BIN = 'python3'
        VENV_DIR = '.venv'

        EC2_USER = 'ubuntu'
        EC2_HOST = '100.55.67.29'
        DEPLOY_DIR = '/opt/flask-app/staging'

        TEST_MONGO_URI = 'mongodb://localhost:27017/studentdb'
        TEST_SECRET_KEY = 'jenkins-test-secret'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                sh '''
                    echo "Repository checkout completed"
                    git log -1 --oneline
                    ls -la
                '''
            }
        }

        stage('Build - Install Dependencies') {
	    steps {
	        sh '''
	            set -eux

	            ${PYTHON_BIN} --version
	            ${PYTHON_BIN} -m pip --version

	            rm -rf ${VENV_DIR}

	            ${PYTHON_BIN} -m pip install \
	                --user \
	                --break-system-packages \
	                virtualenv

	            ${PYTHON_BIN} -m virtualenv ${VENV_DIR}

	            ${VENV_DIR}/bin/python -m pip install --upgrade pip
	            ${VENV_DIR}/bin/python -m pip install -r requirements.txt

	            ${VENV_DIR}/bin/python -m pip list
	        '''
	    }
	}
	
        stage('Code Validation') {
            steps {
                sh '''
                    set -eux

                    ${VENV_DIR}/bin/python -m py_compile app.py
                    ${VENV_DIR}/bin/python -m py_compile test_app.py

                    ${VENV_DIR}/bin/bandit -r app.py -ll || true
                '''
            }
        }

        stage('Test - Pytest') {
            steps {
                withEnv([
                    "MONGO_URI=${TEST_MONGO_URI}",
                    "SECRET_KEY=${TEST_SECRET_KEY}"
                ]) {
                    sh '''
                        set -eux

                        ${VENV_DIR}/bin/pytest \
                          -v \
                          --junitxml=test-results.xml
                    '''
                }
            }

            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: 'test-results.xml'
                }
            }
        }

        stage('Build Deployment Package') {
            steps {
                sh '''
                    set -eux

                    rm -rf deployment-package
                    mkdir -p deployment-package

                    cp -r app.py \
                          requirements.txt \
                          templates \
                          Dockerfile \
                          .dockerignore \
                          docker-compose.yml \
                          deploy \
                          deployment-package/

                    tar -czf flask-staging-${BUILD_NUMBER}.tar.gz \
                        -C deployment-package .
                '''

                archiveArtifacts(
                    artifacts: 'flask-staging-*.tar.gz',
                    fingerprint: true
                )
            }
        }

        stage('Deploy to Staging') {
            when {
                branch 'main'
            }

            steps {
                sshagent(credentials: ['flask-ec2-ssh']) {
                    sh '''
                        set -eux

                        ssh -o StrictHostKeyChecking=no \
                            ${EC2_USER}@${EC2_HOST} \
                            "mkdir -p ${DEPLOY_DIR}"

                        scp -o StrictHostKeyChecking=no \
                            flask-staging-${BUILD_NUMBER}.tar.gz \
                            ${EC2_USER}@${EC2_HOST}:/tmp/

                        ssh -o StrictHostKeyChecking=no \
                            ${EC2_USER}@${EC2_HOST} "
                                set -e

                                rm -rf ${DEPLOY_DIR:?}/*

                                tar -xzf \
                                    /tmp/flask-staging-${BUILD_NUMBER}.tar.gz \
                                    -C ${DEPLOY_DIR}

                                chmod +x \
                                    ${DEPLOY_DIR}/deploy/deploy.sh

                                cd ${DEPLOY_DIR}

                                ./deploy/deploy.sh staging

                                rm -f \
                                    /tmp/flask-staging-${BUILD_NUMBER}.tar.gz
                            "
                    '''
                }
            }
        }

        stage('Verify Staging') {
            when {
                branch 'main'
            }

            steps {
                sh '''
                    set -eux

                    curl --fail \
                         --retry 10 \
                         --retry-delay 5 \
                         http://${EC2_HOST}:5000/
                '''
            }
        }
    }

    post {

        success {
            echo "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
            echo "Staging URL: http://${env.EC2_HOST}:5000"
            echo "Build URL: ${env.BUILD_URL}"

            script {
                try {
                    emailext(
                        to: 'prassana.ganesh@gmail.com',
                        subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                        body: """
Jenkins pipeline completed successfully.

Job: ${env.JOB_NAME}
Build: ${env.BUILD_NUMBER}
Status: ${currentBuild.currentResult}
Branch: ${env.BRANCH_NAME ?: 'main'}
Staging URL: http://${env.EC2_HOST}:5000
Build URL: ${env.BUILD_URL}
"""
                    )

                    echo 'Success email notification sent.'
                } catch (Exception e) {
                    echo 'Email notification could not be sent.'
                    echo "Reason: ${e.getMessage()}"
                    echo 'SMTP or Email Extension configuration requires Jenkins administrator access.'
                    echo 'The pipeline will continue without email notification.'
                }
            }
        }

        failure {
            echo "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
            echo "Build URL: ${env.BUILD_URL}"

            script {
                try {
                    emailext(
                        to: 'prassana.ganesh@gmail.com',
                        subject: "FAILED: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                        body: """
Jenkins pipeline failed.

Job: ${env.JOB_NAME}
Build: ${env.BUILD_NUMBER}
Status: ${currentBuild.currentResult}
Branch: ${env.BRANCH_NAME ?: 'main'}
Build URL: ${env.BUILD_URL}

Open the Jenkins build console to review the error.
"""
                    )

                    echo 'Failure email notification sent.'
                } catch (Exception e) {
                    echo 'Email notification could not be sent.'
                    echo "Reason: ${e.getMessage()}"
                    echo 'SMTP or Email Extension configuration requires Jenkins administrator access.'
                    echo 'The original pipeline failure is recorded in the console output.'
                }
            }
        }

        unstable {
            echo "UNSTABLE: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
            echo "Build URL: ${env.BUILD_URL}"
        }

        aborted {
            echo "ABORTED: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
            echo "Build URL: ${env.BUILD_URL}"
        }

        always {
            echo "Pipeline completed with status: ${currentBuild.currentResult}"
            echo "Job: ${env.JOB_NAME}"
            echo "Build Number: ${env.BUILD_NUMBER}"
            echo "Build URL: ${env.BUILD_URL}"

            deleteDir()
        }
    }
}
