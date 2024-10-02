variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "11.0.0.0/16"
}

variable "subnets" {
  description = "List of subnet CIDRs and availability zones"
  type = object({
    name              = string
    availability_zones = list(string)
   public_subnets_additional_tags = list(object({
      name  = string
      value = string
    }))
    private_subnets_additional_tags = list(object({
      name  = string
      value = string
    }))
  })
}

