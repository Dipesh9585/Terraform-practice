terraform{
    backend "s3"{
        bucket = "doip-s3-007"
        key = "terraform.tfstate"
        region = "us-west-2"
        encrypt = true
        use_lockfile = true
    }
}