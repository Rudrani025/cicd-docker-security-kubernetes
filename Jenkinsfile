
pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'byrudrahobique'
        IMAGE_NAME = 'byrudrahobique/cicd-flask-app'
        KUBECONFIG = '/var/jenkins_home/.kube/config'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    env.IMAGE_TAG = "${BUILD_NUMBER}"
                    env.FULL_IMAGE = "${IMAGE_NAME}:${IMAGE_TAG}"
                }
                sh 'docker build -t "$FULL_IMAGE" .'
            }
        }

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    set +e
                    trivy image \
                      --severity HIGH,CRITICAL \
                      --exit-code 1 \
                      --format table \
                      --output trivy-report.txt \
                      "$FULL_IMAGE"
                    SCAN_STATUS=$?
                    set -e

                    cat trivy-report.txt
                    exit $SCAN_STATUS
                '''
            }
            post {
                always {
                    archiveArtifacts artifacts: 'trivy-report.txt',
                                     allowEmptyArchive: true
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DH_USER',
                    passwordVariable: 'DH_TOKEN'
                )]) {
                    sh '''
                        set +x
                        echo "$DH_TOKEN" | docker login \
                          -u "$DH_USER" --password-stdin
                        docker push "$FULL_IMAGE"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                sh '''
                    DIGEST=$(docker inspect \
                      --format='{{index .RepoDigests 0}}' "$FULL_IMAGE")

                    if [ -z "$DIGEST" ]; then
                        echo "Image digest not found. Deployment stopped."
                        exit 1
                    fi

                    sed "s|IMAGE_PLACEHOLDER|$DIGEST|g" \
                      k8s/deployment.yaml | kubectl apply -f -

                    kubectl apply -f k8s/service.yaml

                    kubectl rollout status deployment/flask-app \
                      --timeout=180s
                '''
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed: image scanned and deployed.'
        }
        failure {
            echo 'Pipeline failed. Check the Trivy report and console output.'
        }
    }
}
