pipeline {
  agent any

  options {
    timestamps()
    timeout(time: 45, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '20'))
  }

  environment {
    CI = 'true'
    JWT_SECRET = 'ci-jenkins-secret'
    SELENIUM_REPORT_DIR = "${WORKSPACE}/docs/qa/reports/jenkins-${BUILD_NUMBER}"
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Toolchain') {
      steps {
        sh '''
          node --version
          java -version
          mvn -version
          docker --version
        '''
      }
    }

    stage('Selenium E2E smoke') {
      steps {
        sh 'chmod +x scripts/run-selenium-ci.sh scripts/run-selenium-smoke.sh'
        // Bind OPENAI_API_KEY in the job (Secret text) or uncomment withCredentials below for @chat scenarios.
        // withCredentials([string(credentialsId: 'openai-api-key', variable: 'OPENAI_API_KEY')]) {
        sh 'bash scripts/run-selenium-ci.sh'
        // }
      }
    }
  }

  post {
    always {
      junit allowEmptyResults: true, testResults: '**/cucumber.junit.xml'
      archiveArtifacts artifacts: 'docs/qa/reports/**/selenium/**', allowEmptyArchive: true, fingerprint: true
      archiveArtifacts artifacts: 'tests/selenium-java/target/cucumber-reports/*', allowEmptyArchive: true
      archiveArtifacts artifacts: 'tests/selenium-java/target/surefire-reports/**', allowEmptyArchive: true
    }
    failure {
      sh 'tail -40 /tmp/sample3-selenium-ci-api.log 2>/dev/null || true'
      sh 'tail -40 /tmp/sample3-selenium-ci-ui.log 2>/dev/null || true'
    }
  }
}