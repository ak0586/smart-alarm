# Architectural Design Document — Smart Alarm ⏰

This document outlines the architectural patterns, data flow mechanisms, and design principles implemented in the **Smart Alarm** application.

---

## Architectural Principles

The application is structured using **Feature-First Clean Architecture**, combining the benefits of domain-driven design with modular organization. Features are self-contained folders containing three distinct layers:

```
[Presentation Layer]  -->  [Domain Layer]  <--  [Data Layer]
(Widgets, Providers)       (Entities, UseCases) (Models, Repositories, DataSources)
```

1. **Presentation Layer**: Contains UI widgets, screens, and Riverpod providers (using `StateNotifierProvider` and `Provider`). It is strictly decoupled from data serialization and direct network requests.
2. **Domain Layer**: The core business logic of the app. It contains pure Dart entities and use cases. This layer has **zero dependencies** on external packages (except state utilities like `Equatable`).
3. **Data Layer**: Responsible for fetching and persisting data. It contains models (which inherit from entities and add JSON serialization), repositories implementations, and data sources (local Hive and remote Firestore).

---

## Technical Architecture Overview

```mermaid
graph TD
    %% Presentation Layer
    subgraph Presentation
        UI[UI Widgets & Screens]
        NP[Riverpod Providers]
        CN[AlarmCrudNotifier]
    end

    %% Domain Layer
    subgraph Domain
        UC[Use Cases]
        Ent[AlarmEntity]
    end

    %% Data Layer
    subgraph Data
        Repo[AlarmRepositoryImpl]
        HDS[HiveAlarmDataSource]
        FDS[FirestoreAlarmDataSource]
    end

    %% Storage & Remote
    subgraph Storage
        Hive[(Local Hive DB)]
        Fire[(Firebase Firestore)]
    end

    UI --> NP
    NP --> CN
    CN --> UC
    UC --> Ent
    UC --> Repo
    Repo --> HDS
    Repo --> FDS
    HDS --> Hive
    FDS --> Fire
```

---

## Offline-First Sync Engine

The application implements a resilient write-ahead sync queue to handle intermittent network conditions.

### Write Lifecycle Flow

```mermaid
sequenceDiagram
    participant UI as UI Screen
    participant UC as UseCase / Repos
    participant Local as Hive (Local Cache)
    participant Queue as Pending Sync Queue
    participant Remote as Firestore (Remote DB)
    participant Net as Network Monitor

    UI->>UC: Create / Modify Alarm
    UC->>Local: Write immediately (Cache)
    Note over UC,Local: User gets instant feedback
    UC->>Net: Check connection
    alt Is Online
        UC->>Remote: Push mutation
    else Is Offline
        UC->>Queue: Enqueue mutation payload
    end
    
    Note over Net,Queue: Network Restored Event
    Net->>UC: Trigger Drain Queue
    UC->>Queue: Read pending payloads
    UC->>Remote: Batch upload mutations
    UC->>Queue: Clear successfully sync'd tasks
```

### Reconciliation Logic

- **Firestore Wins**: If conflicting mutations are detected, Cloud Firestore acts as the source of truth based on the `updatedAt` server timestamp.
- **Draining Batching**: When connectivity is restored, the `drainSyncQueue()` helper executes serial transactions to preserve the exact sequence of local mutations.

---

## State Management Approach

We adhere to a robust Riverpod setup **without code-generation** annotations (e.g., no `@riverpod` or `@freezed`). 

- **Plain Providers**: For dependency injection (repositories, use cases).
- **StateNotifierProviders**: For state propagation of interactive widgets (e.g., `AlarmCrudNotifier`).
- **StreamProviders**: For reactive collections like the alarms list.

This guarantees:
- Fast compilation times without `build_runner`.
- Easy-to-trace stack traces.
- Standardized boilerplate that looks clean and handmade.

---

## Local Notification Architecture

Alarms are scheduled using the `flutter_local_notifications` package. Because mobile operating systems (especially Android) restrict background operations to save battery, we schedule alarms using:

- **Zoned Scheduling**: Alarms are set using `zonedSchedule` to respect timezone changes and daylight saving time adjustments.
- **Exact Alarms**: High-precision scheduling is configured via Android's `AlarmManager` exact alarm permissions.
- **Persistent Alarm IDs**: Alarm notification IDs are derived from a hash of the UUID (`AlarmTimeUtils.notifId`) to ensure scheduling actions are idempotent and overwrite existing ones rather than accumulating duplicates.
