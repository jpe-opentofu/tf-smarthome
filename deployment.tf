data "aws_s3_object" "deployment" {
  bucket = var.deployment_bucket
  key    = var.deployment_key
}

locals {
  deployment = jsondecode(data.aws_s3_object.deployment.body)
}
