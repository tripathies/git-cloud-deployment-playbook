targetScope = 'resourceGroup'

@description('Azure region for the shared runner platform.')
param location string = resourceGroup().location
param environmentName string = 'cae-gha-runners-dev'
param githubOwner string = 'tripathies'
param githubAppId string
param githubAppInstallationId string

@secure()
@description('GitHub App PEM private key. Never commit this value.')
param githubAppPrivateKey string

@description('Public GHCR image pinned by digest.')
param runnerImage string

@description('Private repositories to enable. Pilot with rahulsite only.')
param repositoryNames array = [
  'rahulsite'
]

param runnerLabelPrefix string = 'aca'

@description('Optional existing Log Analytics workspace customer ID. Empty disables ingestion.')
param logAnalyticsCustomerId string = ''

@secure()
@description('Optional existing workspace shared key.')
param logAnalyticsSharedKey string = ''

@minValue(1)
@maxValue(2)
param maxExecutionsPerRepository int = 1

@allowed([1, 2])
param runnerCpu int = 1

@allowed(['1Gi', '2Gi', '4Gi'])
param runnerMemory string = '2Gi'

var appLogsConfiguration = empty(logAnalyticsCustomerId)
  ? {
      destination: 'none'
    }
  : {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logAnalyticsCustomerId
        sharedKey: logAnalyticsSharedKey
      }
    }

var repositoryJobs = [
  for repoName in repositoryNames: {
    repoName: repoName
    normalizedName: toLower(replace(repoName, '_', '-'))
    jobName: concat('gha-', toLower(replace(repoName, '_', '-')))
    runnerLabel: concat(runnerLabelPrefix, '-', toLower(replace(repoName, '_', '-')))
  }
]

resource managedEnvironment 'Microsoft.App/managedEnvironments@2025-01-01' = {
  name: environmentName
  location: location
  properties: {
    appLogsConfiguration: appLogsConfiguration
  }
}

resource runnerJobs 'Microsoft.App/jobs@2025-01-01' = [for repo in repositoryJobs: {
  name: repo.jobName
  location: location
  properties: {
    environmentId: managedEnvironment.id
    configuration: {
      triggerType: 'Event'
      replicaTimeout: 3600
      replicaRetryLimit: 0
      eventTriggerConfig: {
        parallelism: 1
        replicaCompletionCount: 1
        scale: {
          minExecutions: 0
          maxExecutions: maxExecutionsPerRepository
          pollingInterval: 30
          rules: [
            {
              name: concat('github-', repo.normalizedName)
              type: 'github-runner'
              metadata: {
                githubAPIURL: 'https://api.github.com'
                owner: githubOwner
                runnerScope: 'repo'
                repos: repo.repoName
                labels: repo.runnerLabel
                targetWorkflowQueueLength: '1'
                enableEtags: 'true'
                applicationID: githubAppId
                installationID: githubAppInstallationId
              }
              auth: [
                {
                  triggerParameter: 'appKey'
                  secretRef: 'github-app-private-key'
                }
              ]
            }
          ]
        }
      }
      secrets: [
        {
          name: 'github-app-private-key'
          value: githubAppPrivateKey
        }
      ]
    }
    template: {
      containers: [
        {
          name: 'runner'
          image: runnerImage
          resources: {
            cpu: runnerCpu
            memory: runnerMemory
          }
          env: [
            { name: 'GITHUB_OWNER', value: githubOwner },
            { name: 'GITHUB_REPOSITORY', value: repo.repoName },
            { name: 'GITHUB_APP_ID', value: githubAppId },
            { name: 'GITHUB_APP_INSTALLATION_ID', value: githubAppInstallationId },
            { name: 'RUNNER_LABEL', value: repo.runnerLabel },
            { name: 'GITHUB_APP_PRIVATE_KEY', secretRef: 'github-app-private-key' }
          ]
        }
      ]
    }
  }
}]

output containerAppsEnvironmentId string = managedEnvironment.id
output runnerJobNames array = [for repo in repositoryJobs: repo.jobName]
output runnerLabels array = [for repo in repositoryJobs: repo.runnerLabel]
