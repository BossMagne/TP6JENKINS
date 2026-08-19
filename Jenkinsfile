pipeline {
    agent { label 'aws-lab' }

    options {
        timeout(time: 15, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    parameters {
        string(name: 'VPC_ID', defaultValue: '', description: 'ID du VPC de laboratoire')
        string(name: 'SOURCE_CIDR', defaultValue: '', description: 'Source autorisee (CIDR), ex: 172.31.33.233/32')
        string(name: 'PORT', defaultValue: '22', description: 'Port a autoriser')
        string(name: 'OWNER', defaultValue: '', description: 'Proprietaire de la ressource')
        string(name: 'EXPIRY_DATE', defaultValue: '', description: 'Date d expiration prevue (YYYY-MM-DD)')
        booleanParam(name: 'DELETE_AFTER_VALIDATION', defaultValue: true, description: 'Supprimer automatiquement la ressource apres verification')
    }

    stages {
        stage('Validation des paramètres') {
            steps {
                script {
                    if (params.VPC_ID.trim() == '') {
                        error("VPC_ID est obligatoire")
                    }
                    if (params.SOURCE_CIDR.trim() == '') {
                        error("SOURCE_CIDR est obligatoire")
                    }
                    if (params.SOURCE_CIDR.trim() == '0.0.0.0/0') {
                        error("Regle ouverte a 0.0.0.0/0 interdite sans instruction explicite du formateur")
                    }
                    if (params.OWNER.trim() == '') {
                        error("OWNER est obligatoire (tag)")
                    }
                    if (params.EXPIRY_DATE.trim() == '') {
                        error("EXPIRY_DATE est obligatoire (tag)")
                    }
                }
                echo "Contexte validé : VPC=${params.VPC_ID}, source=${params.SOURCE_CIDR}, port=${params.PORT}"
            }
        }

        stage('Identification VPC/Subnets') {
            steps {
                sh """
                    aws ec2 describe-vpcs --vpc-ids ${params.VPC_ID} --output table
                    aws ec2 describe-subnets --filters Name=vpc-id,Values=${params.VPC_ID} --output table
                """
            }
        }

        stage('Création Security Group') {
            steps {
                sh """
                    ./create-sg.sh ${params.VPC_ID} ${params.SOURCE_CIDR} ${params.PORT} "${params.OWNER}" ${params.EXPIRY_DATE}
                """
            }
        }

        stage('Vérification des règles') {
            steps {
                sh './verify-sg.sh'
            }
        }

        stage('Approbation avant suppression') {
            when {
                expression { params.DELETE_AFTER_VALIDATION }
            }
            steps {
                input message: "Confirmer la suppression du Security Group de test après vérification ?", ok: 'Supprimer'
            }
        }

        stage('Suppression de la ressource') {
            when {
                expression { params.DELETE_AFTER_VALIDATION }
            }
            steps {
                sh './delete-sg.sh'
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'sg-verification-report.json', allowEmptyArchive: true
            echo "Build #${env.BUILD_NUMBER} terminé — statut : ${currentBuild.currentResult}"
        }
    }
}
