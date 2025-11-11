# Expense Splitter — Clarity Smart Contract

A minimal Clarity contract for dividing group expenses evenly among participants on the Stacks blockchain.

## Summary
- Admin registers participants.
- Admin records an expense which is split equally across participants.
- Participants have per-user balances and can withdraw owed STX.

## Features
- Admin-controlled participant management
- Equal expense splitting
- Per-participant balance tracking
- Secure STX withdrawals
- Read-only getters for balances and admin info

## Contract API

Public functions
- add-participant (user: principal) — Admin-only: add a participant.
- split-expense (total: uint) — Admin-only: record an expense and credit participant balances.
- withdraw () — Participant-only: withdraw positive STX balance.

Read-only
- get-balance (user: principal) -> int
- get-admin () -> principal
- get-total-participants () -> uint

## Error codes
- u100 ERR-NOT-AUTHORIZED
- u101 ERR-NOT-PARTICIPANT
- u102 ERR-ALREADY-ADDED
- u103 ERR-NOTHING-TO-WITHDRAW
- u104 ERR-NO-PARTICIPANTS

## Development & Testing
Prerequisites
- Rust & Node (for Clarinet)
- Clarinet (https://github.com/hirosystems/clarinet)

Run tests
```bash
clarinet test
