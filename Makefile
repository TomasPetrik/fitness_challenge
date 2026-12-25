.PHONY: bootstrap analyze test go-test marketing-continue-test marketing-preview-test training-preview mobile-release deploy-backend deploy-backend-promote deploy-marketing

bootstrap:
	fvm dart pub get
	fvm dart run melos bootstrap

analyze:
	fvm dart run melos run analyze

test:
	fvm dart run melos run test

go-test:
	cd apps/backend && go test ./...

marketing-continue-test:
	node --test apps/marketing/lib/continue-app-open.test.mjs
	node tools/marketing/gen-continue-js.mjs --check

marketing-preview-test:
	node --test tools/marketing/build-plan-preview.test.mjs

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