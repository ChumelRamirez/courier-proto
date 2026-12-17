# courier-proto

[![CI](https://github.com/ChumelRamirez/courier-proto/actions/workflows/ci.yml/badge.svg)](https://github.com/ChumelRamirez/courier-proto/actions/workflows/ci.yml)

The gRPC and event contracts for **Courier**, a real-time messaging system built as Go microservices. Every Courier service imports its client and server stubs from this module, so a contract change is a single reviewed PR here instead of six drifting copies.

> Part of Courier: [deploy & architecture](https://github.com/ChumelRamirez/courier-deploy) · **proto** · [gateway](https://github.com/ChumelRamirez/courier-gateway) · [user](https://github.com/ChumelRamirez/courier-user) · [chat](https://github.com/ChumelRamirez/courier-chat) · [notifications](https://github.com/ChumelRamirez/courier-notifications)

## What's inside

| Package | Kind | Owner | Used by |
| --- | --- | --- | --- |
| `courier.user.v1.UserService` | gRPC | user | gateway, notifications |
| `courier.chat.v1.ChatService` | gRPC | chat | gateway |
| `courier.notifications.v1.NotificationService` | gRPC | notifications | gateway |
| `courier.events.v1.MessageSent` | RabbitMQ event (protobuf body) | chat | notifications |

```
proto/courier/<service>/v1/*.proto   source of truth
gen/go/courier/<service>/v1/         generated Go (committed, so `go get` just works)
```

## Using it from Go

```sh
go get github.com/ChumelRamirez/courier-proto@latest
```

```go
import userv1 "github.com/ChumelRamirez/courier-proto/gen/go/courier/user/v1"

client := userv1.NewUserServiceClient(conn)
resp, err := client.Login(ctx, &userv1.LoginRequest{Login: "ana", Password: "…"})
```

## Changing a contract

```sh
make tools      # buf + protoc-gen-go + protoc-gen-go-grpc, pinned to CI's versions
# edit proto/…
make lint generate
git commit -am "chat: add EditMessage"   # commit the generated code too
```

CI enforces three things on every PR:

1. **`buf lint`** with the `STANDARD` rule set (naming, package versioning, one request/response type per RPC).
2. **`buf breaking`** against `main`, so a renamed field or a changed field number can't ship by accident. Additive changes pass; breaking ones need a new `v2` package.
3. **Generated code is in sync**: CI regenerates and fails on any diff.

Services pin a commit of this module in their `go.mod` (`go get github.com/ChumelRamirez/courier-proto@main`), so a contract change reaches a service only when that service opts in.

## Design notes

- **Versioned packages** (`courier.chat.v1`) leave room for a `v2` next to `v1` during a migration.
- **Events are protobuf too.** `MessageSent` travels over RabbitMQ as a binary protobuf body with `content-type: application/x-protobuf` and the message type name in the AMQP `type` property, so consumers get the same schema guarantees as gRPC callers.
- **Idempotency is in the contract.** `SendMessageRequest.client_msg_id` lets clients retry safely, and `MessageSent.event_id` lets consumers drop redeliveries.

## License

MIT
