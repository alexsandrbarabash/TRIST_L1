# Terraform infrastructure

This directory creates the AWS infrastructure for CloudFlow:

- an EC2 instance based on the latest Canonical Ubuntu 24.04 LTS AMI;
- an EC2 key pair using the local public key;
- a Security Group with public HTTP access and SSH restricted to one IP;
- Docker, the CloudFlow container, and Watchtower through EC2 user data.

Terraform uses the named AWS CLI profile `trist-lab` locally. In GitHub Actions
it uses credentials from repository secrets. No AWS credentials are stored in
this repository.

## Remote state

The state is stored in the private S3 bucket `trist-lab-terraform-state` at
`cloudflow/terraform.tfstate`. S3 state locking is enabled through a
`.tflock` object. Bucket versioning, default encryption, and Block Public Access
must remain enabled.

Before migrating state, attach `state-backend-policy.json` as an inline policy
to the laboratory IAM user `terraform-lab`. The policy grants access only to
the state bucket and its state and lock objects.

Migrate the existing local state exactly once:

```bash
AWS_PROFILE=trist-lab terraform init -migrate-state
```

Review the migration prompt and confirm it. Do not manually upload or edit the
state object.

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
Terraform state is stored remotely in S3 and must never be committed to Git.

## Manual GitHub Actions workflow

The workflow `.github/workflows/terraform.yml` runs only through
`workflow_dispatch`; pushes and pull requests do not trigger it. Configure the
following repository settings before the first run:

- Actions secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, the existing
  `DOCKERHUB_USERNAME`, and `SSH_PUBLIC_KEY`, containing the full text of
  `~/.ssh/cloudflow-lab.pub`;
- Actions variable: `AWS_ACCOUNT_ID`, set to the laboratory AWS account ID.

Never upload the private `~/.ssh/cloudflow-lab` file to GitHub. Only the `.pub`
key is used by the workflow and it is safe to store as a repository secret.

In GitHub, open **Actions → Terraform infrastructure → Run workflow** and select:

- `plan` to inspect drift without changing resources;
- `apply` to create or update infrastructure;
- `destroy` to remove it, with `DESTROY` in the confirmation field.

Each run also requires the current public IPv4 address in `/32` CIDR form. A
concurrency group prevents two infrastructure operations from running at once.
