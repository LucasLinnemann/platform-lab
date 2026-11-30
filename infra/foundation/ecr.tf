resource "aws_ecr_repository" "hello" {
  name                 = "platform-lab/hello"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}