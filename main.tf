provider "aws" {
  access_key                  = "desafio1"
  secret_key                  = "desafio1"
  region                      = "us-east-1"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  endpoints {
    s3 = "http://s3.localhost.localstack.cloud:4566"
  }
}

locals {
    frontends =[
  "app-nexus-frontend"
]
}

resource "aws_s3_bucket" "nexus-buckets" {
    bucket = local.frontends[0]
}

resource "aws_s3_bucket_website_configuration" "nexus-frontend" {
  bucket = aws_s3_bucket.nexus-buckets.id 

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.nexus.id
  key          = "index.html"
  source       = "./index.html" #
  content_type = "text/html"
  etag         = filemd5("./index.html")
}