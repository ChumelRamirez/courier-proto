.PHONY: generate lint breaking tools

tools: ## install the code generators at the versions CI uses
	go install github.com/bufbuild/buf/cmd/buf@latest
	go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.36.12
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.6.2

generate: ## regenerate gen/go from proto/
	buf generate

lint:
	buf lint

breaking: ## compare against main
	buf breaking --against '.git#branch=main'
