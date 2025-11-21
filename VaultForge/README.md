# VaultForge

A Bitcoin-native achievement and incentive platform built on Stacks blockchain.

## Overview

VaultForge is a decentralized system for managing builder credentials, tracking task completions, and distributing incentives within a blockchain ecosystem. The platform enables transparent recognition of contributions and automated reward distribution.

## Features

- **Builder Registration**: Onboard new contributors with initial credibility ratings
- **Task Management**: Platform admins can publish tasks with defined incentives and complexity ratings
- **Progress Tracking**: Builders can initiate and complete tasks with verified records on-chain
- **Incentive Distribution**: Automatic calculation and distribution of rewards based on task completion
- **Credibility System**: Dynamic reputation scoring based on accumulated experience tokens
- **Transparent Analytics**: Read-only functions for querying builder profiles, task details, and platform statistics

## Contract Functions

### Public Functions

#### `register-builder`
Initializes a new builder profile with default values.

**Returns:** `(ok true)` or error code

#### `publish-task (summary, incentive-amount, complexity-rating)`
Creates a new task (admin only).

**Parameters:**
- `summary`: Task description (max 50 characters)
- `incentive-amount`: Reward value for completion
- `complexity-rating`: Difficulty metric

**Returns:** New task ID or error code

#### `initiate-task (task-id)`
Starts progress tracking for a specific task.

**Parameters:**
- `task-id`: ID of the task to begin

**Returns:** `(ok true)` or error code

#### `finalize-task (task-id, effort-level)`
Completes a task and distributes incentives.

**Parameters:**
- `task-id`: ID of the completed task
- `effort-level`: Contribution metric

**Returns:** `{ payout, updated-credibility }` or error code

#### `withdraw-incentives`
Claims all accumulated incentives from completed tasks.

**Returns:** `{ withdrawn-amount, remaining-balance }` or error code

### Read-Only Functions

#### `get-builder-profile (builder)`
Retrieves complete profile data for a builder.

#### `get-task-info (task-id)`
Returns details about a specific task.

#### `get-builder-task-record (builder, task-id)`
Fetches progress and completion status for a builder's task.

#### `get-platform-incentives-distributed`
Returns total incentives distributed across the platform.

## Data Structures

### Builder Profile
```clarity
{
  credibility-rating: uint,
  experience-tokens: uint,
  incentive-balance: uint,
  tasks-finished: uint,
  recent-activity: uint
}
```

### Task
```clarity
{
  summary: (string-ascii 50),
  incentive-amount: uint,
  complexity-rating: uint,
  is-active: bool
}
```

### Task Record
```clarity
{
  progress-metric: uint,
  completion-verified: bool,
  timestamp-block: uint
}
```

## Error Codes

- `u401` - Unauthorized (not platform admin)
- `u402` - Insufficient progress
- `u403` - Invalid task ID
- `u404` - Duplicate completion attempt
- `u405` - Task locked/inactive
- `u406` - Builder already registered
- `u407` - Builder not registered
- `u408` - Task not initiated

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy vaultforge
```

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
