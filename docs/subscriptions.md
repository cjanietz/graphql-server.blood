# Subscriptions

## Subscription execution and event sources

Implement Producer<C> with authorized, open, poll and close. Supply the same
source and context to subscribe, next_event, enqueue, dequeue and cancel.
The subscription owns its prepared selection. The application owns the
producer, scheduling and context. Open only after checking one root field
and authorization. If open returns false, release any partially acquired
resources there. No live subscription escapes a failed open.

Each Next supplies the root field's value. Nested fields use the normal
dispatcher and completion rules. In tests/subscription_tests.blood an invalid
Int produces an error followed by clean data for 7. Pending yields control
without closing. Complete and Failed terminate the source exactly once.

## Subscription lifecycle and backpressure

On cancellation or disconnect call cancel. Polling after server shutdown
closes an active source. During drain, the host must visit every outstanding
subscription and cancel it, including idle subscriptions. Recheck identity
before delivery using authorized. Queue capacity is in bytes. An overflow
cancels the affected operation and clears its pending data. Run
`blood --frozen test -k 'subscription lifecycle'` for interleaved fast and slow clients,
expiry during delivery and cancellation racing drain.

## GraphQL SSE

Use graphql_server_http.StreamHandler with http.Reactor.dispatch_stream.
Validate the route and credentials in StreamOwner.open and associate one
subscription with each generational connection ID. Feed next_event results
to sse to append next and terminal complete events. Flush terminal bytes
before closing. Route on_stream_close through StreamOwner.disconnect to
cancel the associated producer on peer close, overflow or shutdown.

## GraphQL WebSocket

Offer graphql-transport-ws. StreamOwner.upgraded receives the detached
descriptor plus any bytes read ahead. The application owns the descriptor,
polling and writes. Instantiate one Socket per connection with an absolute
initialization deadline in host clock units. Call tick even when idle.
Pass buffered bytes to receive and retain the unconsumed suffix. Flush the
outbound buffer before closing. Implement Operations.authenticate, subscribe
and cancel. Deliver operation results by ID with deliver. Call disconnect
on transport loss. The host must enforce a write queue cap for each socket.

The session closes with 4401 before acknowledgement, 4408 on timeout,
4409 for a duplicate active ID and 4429 for repeated initialization.
After [preparing the two dependency graphs](development.md#reproduce-ci)
with Blood 0.0.25, run `sh tests/http.sh test` for masked-frame and SSE checks
in memory. The live loopback matrix exercises ordinary GraphQL HTTP requests
only. The fixture checks the ownership transfer at compile time. The host
must close the detached descriptor and consume any unread bytes once.
