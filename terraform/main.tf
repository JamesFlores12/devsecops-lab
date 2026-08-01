provider "aws" {
  region = "us-east-1"
}
resource "aws_s3_bucket" "bucket_seguro" {
  bucket = "mi-bucket-devsecops-demo-12345"
}
# CORRECCIÓN IaC: Bloqueo explícito de acceso público
resource "aws_s3_bucket_public_access_block" "publico" {
  bucket                  = aws_s3_bucket.bucket_seguro.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
# CORRECCIÓN IaC: Versionado habilitado
resource "aws_s3_bucket_versioning" "versionado" {
  bucket = aws_s3_bucket.bucket_seguro.id
  versioning_configuration {
    status = "Enabled"
  }
}
# CORRECCIÓN IaC: Cifrado con KMS por defecto
resource "aws_s3_bucket_server_side_encryption_configuration" "cifrado" {
  bucket = aws_s3_bucket.bucket_seguro.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}
# CORRECCIÓN IaC: Ciclo de vida del bucket
resource "aws_s3_bucket_lifecycle_configuration" "ciclo_vida" {
  bucket = aws_s3_bucket.bucket_seguro.id
  rule {
    id     = "expiracion-objetos-antiguos"
    status = "Enabled"
    expiration {
      days = 365
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
resource "aws_security_group" "sg_seguro" {
  name        = "sg_ssh_restringido"
  # CORRECCIÓN IaC: Descripción obligatoria en el grupo de seguridad
  description = "Grupo de seguridad que restringe el acceso SSH a la red privada interna"
  ingress {
    description = "Acceso SSH restringido a red privada interna"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    # CORRECCIÓN IaC: Acceso SSH restringido a red privada
    cidr_blocks = ["10.0.0.0/16"]
  }
}
