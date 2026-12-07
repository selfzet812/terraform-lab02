resource "aws_s3_bucket" "unckle" {
  bucket        = var.bucket_name
  force_destroy = false #вроде по дефолту фоллс
}

resource "aws_s3_bucket_versioning" "unckle" {
  bucket = aws_s3_bucket.unckle.id
  versioning_configuration {
    status = "Enabled"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "unckle" {
  bucket = aws_s3_bucket.unckle.id
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "unckle" {
  bucket                  = aws_s3_bucket.unckle.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_ownership_controls" "unckle" {
  bucket = aws_s3_bucket.unckle.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

