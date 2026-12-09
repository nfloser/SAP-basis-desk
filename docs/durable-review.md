# Durable review boundary (unconnected candidate)

This change implements the decision policy and an atomic persistence contract, not a database or authenticated SAP adapter. The report never references either object. No authorization can be obtained from a synthetic decision.

## Contract

A caller provides revision ID, unique command ID, expected version, decision and reason, never an actor or authorization flag. The future trusted gateway derives authenticated identity from the runtime, authorizes access to every exact scope, reads the immutable submitted record and recomputes the complete current plan from authorized data. Only OK conveys an authorized complete view. No unauthorized payload or existence disclosure is allowed. The service validates identity, version, non-self review, OPEN state, structural snapshot and exact equality of current items and ordered steps. It returns STALE without writing if different; re-submission/invalidation and lifecycle policy must be handled by the actual storage service.

The proposed transition changes only state/version and supplies a matching event with actor, reason, revision and command identity. The gateway must atomically recheck the full expected view, current identity/authorization, authoritative inventory and record version under appropriate locks, enforce command uniqueness, persist state and immutable event together or roll back both. Timestamp must come from the trusted server, not caller. A retry of an old version fails without a second write. COMMITTED means the gateway reports a committed transaction; the current tests simulate it only. ERROR is known rollback; UNKNOWN or thrown commit exception is uncertain, must be reconciled via durable command lookup, never automatically retried. No actual commit, locks, storage, server time, submit, invalidation persistence, command lookup, RBAC or privacy enforcement are implemented here.

## Local approval required (#64)

Select an approved custom package/tables and lock objects with Basis/security owners. Store separate immutable revision items/steps and append-only events, versioned state and unique command key, and authenticated author identity. Define authorized scope checks, permitted lifecycle operations, data minimization, audit read rights, retention and backup/restore. Record and test two distinct authenticated users, cross-scope denial, concurrent reviewers, revoked access, inventory changes during commit, crash/rollback and uncertain commit reconciliation. Never modify standard SAP tables or use demo approval to authorize real operations. No production deployment until #7 and #64 are accepted.

Off-stack tests use an in-memory gateway double, not SAP persistence. The portable and default application remain unchanged.
