resource "tls_private_key" "portal" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "ssh_private_key" {
  filename        = "${path.module}/keys/gcp-user-portal.pem"
  content         = tls_private_key.portal.private_key_pem
  file_permission = "0600"
}

resource "local_file" "ssh_public_key" {
  filename        = "${path.module}/keys/gcp-user-portal.pub"
  content         = tls_private_key.portal.public_key_openssh
  file_permission = "0644"
}
