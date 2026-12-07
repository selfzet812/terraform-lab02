output "s3_name" {
  value = aws_s3_bucket.unckle.bucket
}

output "s3_arn" {
  value = aws_s3_bucket.unckle.arn
}


output "s3_region" {
  value = aws_s3_bucket.unckle.region
}
