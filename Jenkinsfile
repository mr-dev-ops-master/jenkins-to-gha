// LEGACY pipeline – uses long-lived AWS access keys stored in Jenkins (credential id: aws-keys)
pipeline {
  agent any
  environment {
    AWS_DEFAULT_REGION = 'eu-west-2'
    TF_IN_AUTOMATION   = 'true'
  }
  stages {
    stage('Lint & Test') {
      steps {
        sh '''
          python3 -m venv .venv
          . .venv/bin/activate
          pip install -q pytest ruff
          ruff check app tests
          python -m pytest -q
        '''
      }
    }
    stage('Terraform Plan') {
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-keys']]) {
          sh '''
            terraform -chdir=infra/app init -input=false
            terraform -chdir=infra/app validate
            terraform -chdir=infra/app plan -input=false -out=tfplan
          '''
        }
      }
    }
    stage('Approve') {
      steps {
        input message: 'Apply this plan to AWS?'
      }
    }
    stage('Terraform Apply') {
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-keys']]) {
          sh 'terraform -chdir=infra/app apply -input=false tfplan'
          sh 'aws lambda invoke --function-name gha-demo out.json && cat out.json'
        }
      }
    }
  }
}
