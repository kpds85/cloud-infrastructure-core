output "repository_urls" {
  description = "Map of repository names to their registry URLs"
  # This loops through all created repos and builds a Name -> URL map
  value = {
    for name, repo in aws_ecr_repository.this : name => repo.repository_url
  }
}
