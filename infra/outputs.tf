output "cloudfront_url" {
  description = "CloudFront distribution URL (your website)"
  value       = "https://${aws_cloudfront_distribution.website.domain_name}"
}

output "s3_bucket_name" {
  description = "S3 bucket name to use in your deploy script"
  value       = aws_s3_bucket.website.id
}
