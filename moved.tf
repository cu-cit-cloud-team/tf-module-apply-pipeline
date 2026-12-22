# Resources that gained a count in v4.3.0 with the addition of create_apply_pipeline.
# These preserve existing resources when upgrading from earlier versions.

moved {
  from = aws_codepipeline.apply-pipeline
  to   = aws_codepipeline.apply-pipeline[0]
}

moved {
  from = aws_cloudwatch_log_group.build-plan
  to   = aws_cloudwatch_log_group.build-plan[0]
}

moved {
  from = aws_cloudwatch_log_group.build-apply
  to   = aws_cloudwatch_log_group.build-apply[0]
}

moved {
  from = aws_codebuild_project.build-plan
  to   = aws_codebuild_project.build-plan[0]
}

moved {
  from = aws_codebuild_project.build-apply
  to   = aws_codebuild_project.build-apply[0]
}

moved {
  from = aws_codestarnotifications_notification_rule.apply-pipeline-notify
  to   = aws_codestarnotifications_notification_rule.apply-pipeline-notify[0]
}

moved {
  from = aws_codestarnotifications_notification_rule.apply-pipeline-alert
  to   = aws_codestarnotifications_notification_rule.apply-pipeline-alert[0]
}

moved {
  from = aws_cloudwatch_event_rule.apply_pipeline_stopped
  to   = aws_cloudwatch_event_rule.apply_pipeline_stopped[0]
}

moved {
  from = aws_cloudwatch_event_target.apply_pipeline_stopped
  to   = aws_cloudwatch_event_target.apply_pipeline_stopped[0]
}

moved {
  from = aws_iam_role.apply-role
  to   = aws_iam_role.apply-role[0]
}

moved {
  from = aws_iam_policy.apply-policy
  to   = aws_iam_policy.apply-policy[0]
}

moved {
  from = aws_iam_role_policy_attachment.apply-policy-attach
  to   = aws_iam_role_policy_attachment.apply-policy-attach[0]
}

moved {
  from = aws_s3_object.post_plan_script
  to   = aws_s3_object.post_plan_script[0]
}
