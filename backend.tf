terraform {
backend "s3" {
bucket = "backend-bucket-v6.0.33"
key    
= "terraform_project/terraform.tfstate"
region = "eu-south-1"
}
}
