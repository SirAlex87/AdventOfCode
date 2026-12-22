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

        stage('Git Revision') {
            steps {
                script {
                    env.GIT_SHA_FULL = sh(
                        script: 'git rev-parse HEAD',
                        returnStdout: true
                    ).trim()

                    env.GIT_SHA_SHORT = sh(
                        script: 'git rev-parse --short=7 HEAD',
                        returnStdout: true
                    ).trim()

                    env.DOCKER_IMAGE_TAG = "sha-${env.GIT_SHA_SHORT}"
                    env.OCI_CREATED = sh(
                        script: "date -u +%Y-%m-%dT%H:%M:%SZ",
                        returnStdout: true
                    ).trim()
                    echo "OCI created: ${env.OCI_CREATED}"

                    echo "Git SHA: ${env.GIT_SHA_FULL}"
                    echo "Docker tag: ${env.DOCKER_IMAGE_TAG}"
                }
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
        stage('Build and Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu
                        set +x

                        export DOCKER_CONFIG="$(mktemp -d)"
                        chmod 700 "$DOCKER_CONFIG"

                        trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                        AUTH="$(printf '%s:%s' "$DOCKERHUB_USERNAME" "$DOCKERHUB_TOKEN" | base64 | tr -d '\\n')"

                        printf '{"auths":{"https://index.docker.io/v1/":{"auth":"%s"}}}\\n' \
                          "$AUTH" > "$DOCKER_CONFIG/config.json"

                        chmod 600 "$DOCKER_CONFIG/config.json"
                        unset AUTH

                        echo "=== BUILDKIT VERSION ==="
                        buildctl --version

                        echo "=== BUILD AND PUSH ==="

                        buildctl \
                          --addr tcp://buildkit:1234 \
                          --tlscacert /home/jenkins/buildkit-certs/ca.crt \
                          --tlscert /home/jenkins/buildkit-certs/client.crt \
                          --tlskey /home/jenkins/buildkit-certs/client.key \
                          build \
                          --frontend dockerfile.v0 \
                          --opt "build-arg:OCI_REVISION=${GIT_SHA_FULL}" \
                          --opt "build-arg:OCI_CREATED=${OCI_CREATED}" \
                          --opt "build-arg:OCI_VERSION=${DOCKER_IMAGE_TAG}" \
                          --local context=. \
                          --local dockerfile=. \
                          --output "type=image,name=docker.io/alessandroborzacchiello/adventofcode:${DOCKER_IMAGE_TAG},push=true"
                        echo "=== PUSH COMPLETED ==="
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
