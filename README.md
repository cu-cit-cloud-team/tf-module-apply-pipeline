# tf-module-apply-pipeline

Terraform module to create Terraform drift, plan, and apply CodePipelines.

## Resources Created

- CodePipeline to run Terraform plan/apply operations. This pipeline contains a manual review step.
- CodePipeline to run drift check on target resources. This pipeline is scheduled with a cron expression.
- CodeBuld projects to support the CodePipelines
- IAM Policies and Roles to support the CodePipelines
- Notifications of Pipeline/Build status sent to Teams

The plan/apply pipeline is optional. See [Deploying Only the Drift Pipeline](#deploying-only-the-drift-pipeline).

## Creating Releases

This module uses automated GitHub releases. To create a new release:

1. Tag your commit with a semantic version:
   ```bash
   git tag v4.4.0
   git push origin v4.4.0
   ```

2. The GitHub Actions workflow will automatically:
   - Create a new GitHub release
   - Generate release notes from commits and PRs
   - Mark pre-release versions (e.g., `v4.1.0-beta`) appropriately

Tag formats supported:
- Stable releases: `v1.2.3`
- Pre-releases: `v1.2.3-alpha`, `v1.2.3-beta`, `v1.2.3-rc1`

## TO DO

- Add configuration options. E.g., send notifications to existing SNS topic instead of creating a new one.
- More documentation

## Change Log

### 4.4.0
- Run the CodeBuild projects on Amazon Linux 2023 build hosts (`host_kernel = "LINUX_KERNEL_6"`).
- Change the CodeBuild image from `aws/codebuild/amazonlinux2-x86_64-standard:3.0` (Amazon Linux 2) to `aws/codebuild/amazonlinux-x86_64-standard:6.0` (Amazon Linux 2023).
  - If the target configuration builds Lambda packages, check that the image [includes the runtime versions](https://docs.aws.amazon.com/codebuild/latest/userguide/available-runtimes.html) they need. The defaults include Python 3.14 and Node.js 24. Python 3.8 and earlier, and Python 3.10, are not preinstalled.
- Add the optional `python_version` variable to select the Python version used by the CodeBuild projects.
- **Requires `hashicorp/aws` provider v6.54.0 or later** (previously v4.9.0). If your configuration constrains the provider to an earlier version, update the constraint and run `terraform init -upgrade`. Review the AWS provider upgrade guides if this crosses a major version.

### 4.3.0
- Add `create_apply_pipeline` variable (default `true`). Set it to `false` to deploy only the drift pipeline, skipping the plan/apply pipeline and the resources that support it.
- `resource_apply_policy_arns` is now required only when `create_apply_pipeline` is `true`.
- Add `moved` blocks so that existing plan/apply pipeline resources are not recreated when upgrading from earlier versions.
- Document module inputs and outputs in the README.
- Fix the "apply" step so that it applies the plan reviewed in the Approval stage. Previously, the saved plan was passed as `-state`, so a new plan was generated and automatically approved. As a result:
  - The "apply" step fails with `Saved plan is stale` if the Terraform state changes after the plan is made. Run the pipeline again.
  - The "plan" step now uses `TF_RECREATE_MISSING_LAMBDA_PACKAGE=true` so the saved plan includes building Lambda packages.
  - The plan artifacts now include `.terraform.lock.hcl` and the `builds/` directory for use by the "apply" step.
  - After upgrading, do not approve a pipeline execution that was planned by an earlier version. Run the pipeline again.
- Fix the "plan" step so that it receives the result of the Terraform plan. As a result:
  - The pipeline execution is stopped before the Approval stage if there are no changes, or only changes to ignored resources.
  - The Plan stage fails if `terraform plan` fails. The errors are now shown in the build log.

### 4.2.1
- Fix CodeBuild failure notification configuration.

### 4.2.0
- Update the "plan" step of the "apply" pipeline to use new capabilities in the "drift" script to ignore specific resources during the "plan" step.
- Update the "plan" step to terminate the pipeline early if no changes are detected (after accounting for ignored resources).
- Enhance "drift" process to generate plan output that can be used in the "apply" step.
- Expand the buildspec cache path for Terraform files.
- Convert the format of CodeBuild failure notifications to Chatbot custom message format.
- Add EventBridge rule to capture CodePipeline stopped events and send them to Chatbot for notification. "Stopped" is not one of the standard  CodePipeline notification events, so this is done via EventBridge.

### 4.1.0
- Add `semantic_version` variable to allow versioning of scripts deployed by this module in S3. Resources that use this module should pass in their own semantic version.
- Enhance drift buildspec to ignore resources listed in a `plan.ignore-resources.txt` present in the source Terraform configuration. Thus a Terraform plan that shows no changes other than (possibly) the resources in `plan.ignore-resources.txt` will be treated as no drift detected.
- Add scripts used by drift buildspec to the shared CodePipeline S3 bucket.
- Add lifecycle policy to CodePipeline S3 bucket to expire objects older than `expire_days` days (default 180 days).

### 4.0.2
- Set `TF_RECREATE_MISSING_LAMBDA_PACKAGE` to `false` in drift buildspec to avoid issues with missing Lambda packages when using `terraform-aws-modules/lambda/aws` module.

### 4.0.1
- Propagate global tags to drift pipeline, which was previously not tagged.
- Add GitHub action to automatically create GitHub releases when a new semantic version tag is pushed.

### 4.0.0 (CTSCRUM-4126)
- Add an "alert" SNS topic that is used for all notifications that represent some sort of abnormal situation (e.g., pileline failure, abort, stop). The existing "notify" SNS topic will be used for normal situations (e.g., pipeline success). The ARN for the "alert" topic is available as the `alerts_sns_topic_arn` output value.
- Add `notify_topic_tags` and `alert_topic_tags` variables to allow specific tagging of the SNS topics this module creates.


### 3.4.1
- Add `logs:ListTagsForResource` privs to build and apply roles

### 3.4.0
- Add public access block (`aws_s3_bucket_public_access_block`) to resource/pipeline bucket
- Add bucket policy (`aws_s3_bucket_policy`) blocking insecure transport to resource/pipeline bucket
- Add `aws_s3_bucket_server_side_encryption_configuration` to resource/pipeline bucket
- Remove private ACL from resource/pipeline bucket
- Add `aws_s3_bucket_ownership_controls` for resource/pipeline bucket

### 3.3.1
- Loosen version restriction on `hashicorp/archive` provider.
- Update references from old `CU-CommunityApps` Github Organization to new `cu-cit-cloud-team` Github Organization.

### 3.3.0
- add tags to IAM role and policy resources

### 3.2.0
- added minimum version of v4.9.0 for AWS provider
- added `aws_s3_bucket_acl` resource
  - This will require that the existing `aws_s3_bucket_aclconfiguration` be imported: `terraform import module.example.aws_s3_bucket_acl.codepipeline_bucket bucket-name,private,private` 
- removed `acl` property from `aws_s3_bucket`

### 3.1.0
- added global tags to `build-drift` CloudWatch log group
- added `log_retention_in_days` variable to allow customization of how long logs are kept

### 3.0.1
- Added tags to `build-plan` CodeBuild project, which was missed in v3.0.0 release.

### 3.0.0
- add output consisting of the ARN of SNS topic where CodePipeline and CodeBuild notifications are sent
- remove use of `tf-module-sns-teams-relay` module
- add tags to all resources that can be tagged

### 2.0.0
- added TF_LOGs configuration option
- added `iam:GetPolicy` and `iam:GetPolicyVersion` privileges for the policies passed in as `resource_plan_policy_arns` and `resource_apply_policy_arns`
- bump `tf-module-sns-teams-relay` version to 1.1.0
- removed unused `environment` variable
- rename `build_cron` variable to `drift_cron`
- added minimal documentation

### 1.0.0
- Initial release that is lacking in documentation and subtlety

## Inputs

### Required

| Name | Description | Type |
|------|-------------|------|
| `namespace` | Prefix used for naming resources created by this module. | `string` |
| `github_codestarconnections_connection_arn` | ARN of the CodeStar connection to GitHub.com that has read access to the repo named in `github_repo`. | `string` |
| `github_repo` | GitHub repo holding the target Terraform configuration, e.g., `my-org/my-repo`. | `string` |
| `terraform_version` | Terraform version required by the target resources, e.g., `1.5.5`. | `string` |
| `terraform_state_bucket` | Name of the S3 bucket holding the Terraform remote state for the target resources. | `string` |
| `terraform_state_key` | Key of the S3 object holding the Terraform remote state for the target resources. | `string` |
| `resource_plan_policy_arns` | ARNs of IAM policies that support `terraform plan` on the target resources. Used by both the drift and plan/apply pipelines. | `list(string)` |
| `resource_apply_policy_arns` | ARNs of IAM policies that support `terraform apply` on the target resources. Required only when `create_apply_pipeline` is `true`; otherwise ignored. | `list(string)` |

### Optional

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `create_apply_pipeline` | Whether to deploy the plan/apply pipeline and its supporting resources. Set to `false` to deploy only the drift pipeline. | `bool` | `true` |
| `git_branch` | Git branch or tag in the repo holding the target Terraform configuration. | `string` | `"main"` |
| `resources_path` | Relative path of the target Terraform configuration in the repo. Include the trailing slash. | `string` | `"resources/"` |
| `github_webhook_enabled` | Whether to run the plan/apply pipeline when commits are made to the target branch. Ignored when `create_apply_pipeline` is `false`. | `bool` | `false` |
| `drift_cron` | EventBridge schedule expression (UTC) for when drift should be checked. | `string` | `"cron(0 12 * * ? *)"` |
| `semantic_version` | Semantic version of the configuration using this module. Separates versions of the scripts this module deploys to S3. | `string` | `"v0.0.0"` |
| `python_version` | Python version used by all CodeBuild projects, e.g., `"3.12"`. Set this to match the Python runtime of any Lambda packages the target configuration builds. The build image default is used when `null`. Versions that are not [preinstalled](https://docs.aws.amazon.com/codebuild/latest/userguide/available-runtimes.html) are [installed during the build](https://docs.aws.amazon.com/codebuild/latest/userguide/runtime-versions.html), which adds to the build time (limited to 10 minutes). | `string` | `null` |
| `tf_log` | Value of the `TF_LOG` environment variable for Terraform operations, e.g., `"DEBUG"`. Not set when `null`. | `string` | `null` |
| `log_retention_in_days` | Number of days to retain CodeBuild logs in CloudWatch. | `number` | `90` |
| `expire_days` | Number of days after which pipeline sources and artifacts in S3 expire. | `number` | `180` |
| `global_tags` | Tags to apply to all taggable resources. | `map` | `{}` |
| `notify_topic_tags` | Additional tags for the SNS topic used for normal notifications. | `map(string)` | `{}` |
| `alert_topic_tags` | Additional tags for the SNS topic used for alerts. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `notifications_sns_topic_arn` | ARN of the SNS topic where normal CodePipeline and CodeBuild notifications are sent. |
| `alerts_sns_topic_arn` | ARN of the SNS topic where abnormal CodePipeline and CodeBuild notifications are sent. |

## Example Use

```

module "apply_pipeline" {
  source = "github.com/cu-cit-cloud-team/tf-module-apply-pipeline.git?ref=v4.4.0"
  
  namespace = "tf-example"
  
  # cornell-cloud-devops-GH-user
  github_codestarconnections_connection_arn = "arn:aws:codestar-connections:us-east-1:123456789012:connection/abcdef123456"

  terraform_version      = "1.0.10"
  terraform_state_bucket = "my-tf-bucket"
  terraform_state_key    = "prod/tf-example/resources/terraform.state"
  github_repo = "cu-cit-cloud-team/tf-example"
  git_branch  = "main"
  resource_plan_policy_arns = [
    "arn:aws:iam::123456789012:policy/tf-example-plan-privs"
  ]
  resource_apply_policy_arns = [
	"arn:aws:iam::123456789012:policy/tf-example-apply-privs"
  ]
	global_tags = {
      Terraform = "true"
      Environment = "dev"
      Application = "tf-example"
  }
}

```

### Deploying Only the Drift Pipeline

Set `create_apply_pipeline = false` and omit `resource_apply_policy_arns`:

```
module "drift_pipeline" {
  source = "github.com/cu-cit-cloud-team/tf-module-apply-pipeline.git?ref=v4.4.0"

  create_apply_pipeline = false

  namespace = "tf-example"

  github_codestarconnections_connection_arn = "arn:aws:codestar-connections:us-east-1:123456789012:connection/abcdef123456"

  terraform_version      = "1.0.10"
  terraform_state_bucket = "my-tf-bucket"
  terraform_state_key    = "prod/tf-example/resources/terraform.state"
  github_repo            = "cu-cit-cloud-team/tf-example"
  resource_plan_policy_arns = [
    "arn:aws:iam::123456789012:policy/tf-example-plan-privs"
  ]
}
```

This skips the following:

- the plan/apply CodePipeline and its notification rules
- the plan and apply CodeBuild projects and their CloudWatch log groups
- the apply IAM role and policy
- the script used only by the plan step

Resources shared with the drift pipeline (S3 bucket, SNS topics, and the pipeline and build IAM roles) are still created.

**Setting this to `false` on an existing deployment destroys the resources listed above, including the plan and apply logs in CloudWatch.** Existing pipeline artifacts in S3 are kept until they expire after `expire_days` days.
