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

        stage('Build Docker Image') {
            steps {
                sh '''
                    set -eu

                    echo "=== BUILDKIT VERSION ==="
                    buildctl --version

                    echo "=== BUILDKIT BUILD ==="

                    buildctl \
                      --addr tcp://buildkit:1234 \
                      --tlscacert /home/jenkins/buildkit-certs/ca.crt \
                      --tlscert /home/jenkins/buildkit-certs/client.crt \
                      --tlskey /home/jenkins/buildkit-certs/client.key \
                      build \
                      --frontend dockerfile.v0 \
                      --local context=. \
                      --local dockerfile=. \
                      --output type=oci,dest=../adventofcode-ci-image.tar

                    echo "=== BUILD COMPLETED ==="
                '''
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
