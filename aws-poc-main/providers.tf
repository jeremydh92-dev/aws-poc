provider "aws" {
  region = "us-east-1"
  
  default_tags {
    tags = {
      Project     = "aws-terraform-poc"
      Environment = "poc"
      ManagedBy   = "terraform"
    }
  }
}
