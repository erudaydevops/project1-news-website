variable "aws_region"     { default = "ap-south-1" }
variable "environment"    { description = "dev, test, or prod" }
variable "instance_type"  { default = "t2.micro" }
variable "key_pair_name"  { description = "AWS Key Pair name for SSH access" }
