.PHONY: run
run:
	go tool tui generate ./internal/tui/...
	go run ./cmd/passbolt
