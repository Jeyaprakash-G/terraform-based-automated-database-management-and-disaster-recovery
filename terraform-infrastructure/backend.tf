terraform {
  backend "s3" {
    bucket       = "level5-dr-terraform-state-678494329917"
    key          = "level5-dr/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}
