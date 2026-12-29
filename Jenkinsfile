pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'tharikapsal/trendify-app:v1'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/tharikapsal/Trend.git'
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh 'docker pull $DOCKER_IMAGE'
            }
        }

        stage('Build Deployment Package') {
            steps {
                echo 'Trendify Docker image is ready for Kubernetes deployment.'
            }
        }
    }

    post {
        success {
            echo 'Trendify CI/CD preparation completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the Jenkins console output.'
        }
    }
}
