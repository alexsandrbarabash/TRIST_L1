# Terraform infrastructure

This directory creates the AWS infrastructure for CloudFlow:

- an EC2 instance based on the latest Canonical Ubuntu 24.04 LTS AMI;
- an EC2 key pair using the local public key;
- a Security Group with public HTTP access and SSH restricted to one IP;
- Docker, the CloudFlow container, and Watchtower through EC2 user data.

Terraform uses the named AWS CLI profile `trist-lab`. No AWS credentials are
stored in this repository.

## Configure local variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and set the Docker Hub username and your current public
IPv4 address with the `/32` suffix. The file is intentionally ignored by Git.

## Validate and inspect changes

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Always inspect the complete plan before creating resources. Confirm that the
selected AWS account and region are the intended laboratory environment.

## Create and inspect the infrastructure

```bash
terraform apply
terraform output
```

EC2 user data may need a few minutes to install Docker and start the containers.
If needed, connect by SSH and inspect `/var/log/cloud-init-output.log`.

## Remove the infrastructure

```bash
terraform destroy
```

Run `terraform destroy` after the laboratory to avoid ongoing cloud charges.
Terraform state is local and must never be committed to Git.
