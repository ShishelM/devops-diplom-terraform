.PHONY: bootstrap init plan apply destroy

ifneq (,$(wildcard ./.env.s3))
    include .env.s3
    export
endif

bootstrap:
	cd bootstrap && terraform init && terraform apply -auto-approve
	yc iam key create --service-account-name diplom-terraform-sa -o authorized_key.json

init:
	cd infra && terraform init -reconfigure \
		-backend-config="bucket=$(S3_BUCKET)" \
		-backend-config="access_key=$(S3_ACCESS_KEY)" \
		-backend-config="secret_key=$(S3_SECRET_KEY)"

plan:
	cd infra && terraform plan

apply:
	cd infra && terraform apply -auto-approve

destroy:
	cd infra && terraform destroy -auto-approve
