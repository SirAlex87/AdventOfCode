pipeline {

   agent {
        label 'docker-agent'
    }

    tools {
        maven 'Maven-3.9'
    }

    options {
        timestamps()
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Environment') {
            steps {
                sh 'java -version'
                sh 'git --version'
                sh 'mvn --version'
            }
        }

        stage('Build and Test') {
            steps {
                sh 'mvn --batch-mode clean verify'
            }
        }

        stage('Archive Artifact') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    fingerprint: true,
                    onlyIfSuccessful: true
                )
            }
        }

        stage('Verify Docker Hub Credential') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        if [ -n "$DOCKERHUB_USERNAME" ] && [ -n "$DOCKERHUB_TOKEN" ]; then
                            echo "Docker Hub credentials: PASS"
                        else
                            echo "Docker Hub credentials: FAIL"
                            exit 1
                        fi
                    '''
                }
            }
        }
    }

    post {

        success {
            echo 'Jenkins Maven CI: BUILD SUCCESS'
        }

        failure {
            echo 'Jenkins Maven CI: BUILD FAILURE'
        }
    }
}
