.PHONY: bootstrap analyze test go-test training-preview mobile-release deploy-backend deploy-backend-promote deploy-marketing

bootstrap:
	dart pub get
	dart run melos bootstrap

analyze:
	dart run melos run analyze

test:
	dart run melos run test

go-test:
	cd apps/backend && go test ./...

training-preview:
	./tooling/build_training_preview.sh

mobile-release:
	./tooling/build-production.sh

deploy-backend:
	./infrastructure/deploy/backend/deploy.sh dev

deploy-backend-promote:
	./infrastructure/deploy/backend/promote.sh

deploy-marketing:
	./infrastructure/deploy/marketing.sh