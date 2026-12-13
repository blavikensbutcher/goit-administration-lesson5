terraform {
  backend "s3" {
    # Supply bucket and dynamodb_table with -backend-config during terraform init.
    key                 = "lesson-5/terraform.tfstate"
    region              = "us-east-1"
    allowed_account_ids = ["703697786238"]
    encrypt             = true
  }
}
