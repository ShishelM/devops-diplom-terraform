.PHONY: init plan apply destroy

# Подгружаем S3 ключи из локального файла .env.s3 (добавлен в .gitignore)
ifneq (,$(wildcard ./.env.s3))
    include .env.s3
    export
endif

init:
	cd infra && terraform init -reconfigure \
		-backend-config="access_key=$(S3_ACCESS_KEY)" \
		-backend-config="secret_key=$(S3_SECRET_KEY)"

plan:
	cd infra && terraform plan

apply:
	cd infra && terraform apply -auto-approve

destroy:
	cd infra && terraform destroy -auto-approve
