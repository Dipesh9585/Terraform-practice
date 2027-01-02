resource "terraform_data" "servers" {
  count = 3

  input = "server-${count.index + 1}"
}