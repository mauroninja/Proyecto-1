pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 15, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        // Nombre propio para no chocar con otros proyectos de Docker Compose
        COMPOSE_PROJECT_NAME = 'proyecto1-ci'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Pruebas unitarias') {
            steps {
                // Las pruebas corren dentro de un contenedor de Node
                sh 'docker build -f Dockerfile.test -t proyecto1-tests .'
                sh 'docker run --rm proyecto1-tests'
            }
        }

        stage('Construir imagenes') {
            steps {
                sh 'docker compose build'
            }
        }

        stage('Levantar contenedores') {
            steps {
                sh 'docker compose up -d'
                sh 'docker compose ps'
            }
        }

        stage('Verificar comunicacion') {
            steps {
                // nginx debe poder consultar a la app por su nombre de servicio
                sh 'sh scripts/verificar-comunicacion.sh'
            }
        }
    }

    post {
        always {
            sh 'docker compose logs --no-color > compose-logs.txt || true'
            archiveArtifacts artifacts: 'compose-logs.txt', allowEmptyArchive: true
            sh 'docker compose down -v || true'
        }
        success {
            echo 'Pipeline ejecutado correctamente'
        }
        failure {
            echo 'El pipeline fallo, revisar los logs de la ejecucion'
        }
    }
}
