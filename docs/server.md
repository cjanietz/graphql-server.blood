# Direct server

## Server configuration

Pass Config and a Hooks implementation to server. Supply exactly one of
sdl and schema. Combining both fails before startup. Plain supplies the
default validation and safe formatter. Config controls parser budgets,
introspection, named operations and the ordered plugin namespace list.

## Server lifecycle

Call start before dispatch. Plugins start in list order. If b fails after
a started, only a receives Stop. Call stop to reject new work and drain
accepted requests. Repeated stop is harmless. The direct entry point takes
an exclusive borrow, so the host must serialize access to one instance.

## Direct operation execution and request context

Pass a Request, borrowed identity or application context and mutable Resolver
to execute_operation. No HTTP grants are needed. A draining server returns an
error without invoking the dispatcher. Keep loaders on the caller's context.
Each call creates fresh plugin locals even after a failure.

## Plugin lifecycle

Implement Hooks.event and dispatch by namespace and stage. Opening callbacks
follow registration order and closing callbacks run in reverse. On a field
hook error, prior callbacks close and Hooks.format selects the safe message.
Use Authorize for policy checks before Early. An early response skips Execute
and still reaches Response. Use the paired events for host-provided timing
and logging. Supply an application sink through the Hooks implementation.

## Response extensions

Set Local.metadata to a string during Response. Each plugin owns its namespace.
Registering the same name twice fails. Event.request_id is server-local.
The server modes test shows two extensions with independent request IDs,
startup rollback, field errors and two equivalent construction modes.
Run blood test -k 'server modes'.
