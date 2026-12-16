pipeline {
  agent any

  options {
    timestamps()
    timeout(time: 90, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '30'))
  }

  parameters {
    booleanParam(name: 'SKIP_DEPLOY', defaultValue: false, description: 'Skip deploy stages (QA-only run)')
    string(name: 'FRONTEND_URL', defaultValue: 'http://localhost:3000', description: 'Deployed frontend base URL for health check')
    string(name: 'BACKEND_URL', defaultValue: 'http://localhost:8000', description: 'Deployed API base URL for health check')
    string(name: 'QA_PASS_RATE_MIN', defaultValue: '95', description: 'Minimum Cucumber scenario pass rate (%) to pass quality gate')
    booleanParam(name: 'RUN_RAZORPAY_ONBOARDING_QA', defaultValue: true, description: 'Run Razorpay onboarding Selenium/Cucumber suite')
  }

  environment {
    WORKSPACE_ROOT = "${WORKSPACE}"
    RAZORPAY_MODULE = 'tests/selenium-java-razorpay-onboarding'
    MOCK_DATA_ROOT = "${WORKSPACE}/features/razorpay_onboarding/mock_data"
    CUCUMBER_REPORT_DIR = "${WORKSPACE}/tests/selenium-java-razorpay-onboarding/target/cucumber-reports"
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Deploy') {
      when {
        expression { return !params.SKIP_DEPLOY }
      }
      parallel {
        stage('Deploy frontend') {
          steps {
            sh '''
              set -euo pipefail
              echo "Deploy frontend to ${FRONTEND_URL}"
              # Replace with your deploy script or downstream job, e.g.:
              # ./scripts/deploy/frontend.sh "${FRONTEND_URL}"
              if [ -x ./scripts/deploy/frontend.sh ]; then
                ./scripts/deploy/frontend.sh "${FRONTEND_URL}"
              else
                echo "No scripts/deploy/frontend.sh — wire your frontend deploy here."
              fi
            '''
          }
        }
        stage('Deploy backend') {
          steps {
            sh '''
              set -euo pipefail
              echo "Deploy backend to ${BACKEND_URL}"
              if [ -x ./scripts/deploy/backend.sh ]; then
                ./scripts/deploy/backend.sh "${BACKEND_URL}"
              else
                echo "No scripts/deploy/backend.sh — wire your backend deploy here."
              fi
            '''
          }
        }
      }
    }

    stage('Post-deploy health') {
      when {
        expression { return !params.SKIP_DEPLOY }
      }
      steps {
        sh '''
          set -euo pipefail
          check_url() {
            name="$1"
            url="$2"
            code="$(curl -sS -o /dev/null -w "%{http_code}" --connect-timeout 15 --max-time 30 "$url" || echo 000)"
            echo "$name $url -> HTTP $code"
            case "$code" in
              2??|3??) ;;
              *) echo "Health check failed for $name" >&2; exit 1 ;;
            esac
          }
          check_url "frontend" "${FRONTEND_URL}/"
          check_url "backend" "${BACKEND_URL}/"
        '''
      }
    }

    stage('Prepare Razorpay mock fixtures') {
      when {
        expression { return params.RUN_RAZORPAY_ONBOARDING_QA }
      }
      steps {
        sh '''
          set -euo pipefail
          if [ ! -f "${MOCK_DATA_ROOT}/files/mock_acme_moa.pdf" ]; then
            python3 "${MOCK_DATA_ROOT}/files/generate_mock_documents.py"
          fi
        '''
      }
    }

    stage('Razorpay onboarding QA') {
      when {
        expression { return params.RUN_RAZORPAY_ONBOARDING_QA }
      }
      steps {
        sh '''
          set -euo pipefail
          cd "${WORKSPACE}/${RAZORPAY_MODULE}"
          mvn -B clean test \
            -Dtest=RunRazorpayOnboardingSmokeTest,RunRazorpayOnboardingTest,RunRazorpayOnboardingNegativeTest \
            -Dheadless=true \
            -Drazorpay.mockDataRoot="${MOCK_DATA_ROOT}" \
            -Dmaven.test.failure.ignore=true
        '''
      }
    }

    stage('Quality gate') {
      when {
        expression { return params.RUN_RAZORPAY_ONBOARDING_QA }
      }
      steps {
        sh '''
          set -euo pipefail
          python3 "${WORKSPACE}/scripts/jenkins/evaluate_cucumber_pass_rate.py" \
            "${CUCUMBER_REPORT_DIR}" \
            --min-rate "${QA_PASS_RATE_MIN}"
        '''
      }
    }
  }

  post {
    always {
      junit allowEmptyResults: true, testResults: '**/target/cucumber-reports/*.junit.xml'
      archiveArtifacts artifacts: 'tests/selenium-java-razorpay-onboarding/target/cucumber-reports/**,tests/selenium-java-razorpay-onboarding/target/screenshots/**', allowEmptyArchive: true, fingerprint: true
    }
    failure {
      echo "Pipeline failed — deploy unhealthy, tests below ${params.QA_PASS_RATE_MIN}% pass rate, or quality gate script error."
    }
  }
}