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
  bucket_name = "app-nexus-frontend"

  mime_types = {
    "html" = "text/html"
    "css"  = "text/css"
    "js"   = "application/javascript"
  }
}

# 1. Criação do Bucket
resource "aws_s3_bucket" "nexus" {
  bucket = local.bucket_name
}

# 2. Configuração de Site Estático
resource "aws_s3_bucket_website_configuration" "nexus_frontend" {
  bucket = aws_s3_bucket.nexus.id

  index_document {
    suffix = "index.html"
  }
}

# 3. Upload apenas dos arquivos estáticos da raiz (.html, .css, .js)
resource "aws_s3_object" "frontend_files" {
  for_each = fileset("${path.module}/", "*.{html,css,js}")

  bucket = aws_s3_bucket.nexus.id
  key    = each.value
  source = "${path.module}/${each.value}"
  content_type = lookup(
    local.mime_types,
    element(split(".", each.value), length(split(".", each.value)) - 1),
    "binary/octet-stream"
  )
  etag = filemd5("${path.module}/${each.value}")
}

# 4. Output da URL
output "website_url" {
  value       = "http://${aws_s3_bucket.nexus.id}.s3-website.localhost.localstack.cloud:4566"
  description = "URL para acessar o frontend no LocalStack"
}