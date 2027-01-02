> Russian version: [controller-sdk.ru.md](controller-sdk.ru.md)

# controller-sdk — spec (draft)

> Status: draft
> Draft. Implementation begins once the spec is approved. Length — one page.
> Statuses: draft → approved (set by the maintainer once the spec is approved) → tests-ready
> (after the tests are committed). The hooks read this line — see specs/project.md.

## Purpose
Connect a Rust service to the Microcore controller: register the running instance, keep
the registration alive, and tell the rest of the service which operation is being handled.

## What it does
| Part (folder of the original) | What it does |
|---|---|
| `client/worker` | Registers the instance (name, version, host, port, `.proto` descriptors of its services) and sends heartbeats with the received id. Runs in the background until shutdown. |
| `context` | Holds the current operation: service, namespace, resource, action. |
| `grpc/interceptor` | For unary and streaming calls, finds the operation by the full gRPC method name and puts it into the context. |
| `grpc/interceptor/methods` | Keeps a snapshot of the methods: requests it once at start through the `controller:sync` channel, receives updates from `controller:sync:methods:snapshot`. |
| `messaging/middleware` | For a bus message, builds the operation from the message descriptor and the service name. |

Settings are the original's: `CONTROLLER_REGISTER_BACKOFF_*` and
`CONTROLLER_HEARTBEAT_BACKOFF_*` (initial pause, maximum, multiplier) with the same defaults.

## What it takes from the runtime
- a request context that carries typed data from one layer to the next;
- a custom gRPC interceptor and a bus middleware with its own state;
- a gRPC channel to build the contract's client on, and conversion of a gRPC error into the runtime's error;
- the bus: a shared manager, a router with a raw handler, a message with an empty body;
- configuration (durations and integers), logging, errors, the shutdown signal.

Besides the runtime: `controller-contract` `v1.2.0` (`.proto`). The descriptors are sent as
original bytes, so that custom options survive (see the runtime's `specs/contracts.md`).

## Public interface (sketch)
Not fixed in this draft: it depends on the runtime's interface spec. Signatures are added
here once that spec is approved, before this one is approved.

## What it does not do
- It does not check access rights — that is `auth-sdk`.
- It does not replace the controller service: that one stays in Go.

## Hidden / exposed
Exposed: the worker, the operation context, the interceptor and the middleware, as in the
original. Hidden: the snapshot format, the channels and the pause calculation.

## Open questions
1. **Crate split.** The plan is a crate per folder plus an umbrella crate, as in the runtime.
2. **MessagePack for the snapshot.** The original decodes it with its own library, apart from
   the bus. Here: through the runtime, or a library named in the crate spec.

## Scenarios (Gherkin)
```gherkin
Feature: connecting a service to the controller

  Scenario: the instance registers and stays alive
    Given the controller is reachable
    When the worker starts
    Then the instance is registered once
    And heartbeats are sent with the received id

  Scenario: the controller no longer knows the instance
    Given a registered instance
    When a heartbeat is answered with NotFound
    Then the instance registers again

  Scenario: the controller is unreachable
    Given registration fails time after time
    Then the pause grows by the multiplier up to the configured maximum
    And each pause is shifted randomly by up to 20 percent

  Scenario: a handler sees its operation
    Given the snapshot contains the called gRPC method
    When a request arrives
    Then the handler reads service, namespace, resource and action from the context

  Scenario: the snapshot has not arrived yet
    When a request arrives before the first snapshot
    Then it is refused with PermissionDenied and the code METHODS_NOT_READY
```

> Expected values in the tests are taken from the behavior of the original (Microcore, Go).
