pipeline {

    agent any

    tools {
        maven 'Maven-3.9'
    }

    options {
        timestamps()
        skipDefaultCheckout(true)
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
