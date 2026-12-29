environment = "dev"
region      = "us-east-1"

# One version behind the newest EKS version, which was 1.37 on 2026-12-29
kubernetes_version = "1.36"

# Worker nodes: size and number of servers
instance_type = "t3.medium"
min_size      = 1
desired_size  = 2
max_size      = 3

