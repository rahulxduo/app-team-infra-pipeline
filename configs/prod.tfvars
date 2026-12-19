# Production environment parameters (non-sensitive configuration only).
# NEVER place secrets, passwords, or SSH private keys in this file.

project_name = "ordersvc"
environment  = "prod"
location     = "eastus"
region_short = "eus"
owner        = "checkout-team"

# Distinct non-overlapping CIDR space from dev (10.10.0.0/16).
vnet_address_space = ["10.20.0.0/16"]

subnets = {
  "app-subnet" = {
    address_prefixes = ["10.20.1.0/24"]
  }
}

app_subnet_name   = "app-subnet"
enable_nsg        = true
allowed_ssh_cidrs = [] # Must remain empty in production; use Bastion/VPN/JIT access.

vm_size        = "Standard_B2s"
admin_username = "azureuser"

# Replace with your actual OpenSSH PUBLIC key (e.g., contents of ~/.ssh/id_ed25519.pub).
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIReplaceWithYourActualEd25519PublicKeyForProdOnly prod@example.com"

# Lowercase alphanumeric (3-12 chars). Combined with prod/eus/st to form a globally unique name.
# Example result: ordsvcprodeusst (change prefix if already taken globally in Azure).
storage_account_prefix   = "ordsvc"
storage_replication_type = "ZRS"

tags = {
  CostCenter = "orders-prod"
  Service    = "orders"
}
