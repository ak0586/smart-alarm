# API and Database Schemas — Smart Alarm ⏰

This document specifies the exact JSON schemas and storage layouts utilized by the local Hive database and Cloud Firestore remote database.

---

## 1. Local Storage Schema (Hive)

The app utilizes three Hive boxes initialized in `HiveService`:

| Box Name | Storage Type | Purpose |
|---|---|---|
| `smart_alarm_alarms` | `Map<dynamic, dynamic>` | Stores the client-side list of alarm configurations. |
| `smart_alarm_pending_sync` | `Map<dynamic, dynamic>` | Stores queue of mutations waiting to sync online. |
| `smart_alarm_settings` | `dynamic` | Stores light/dark mode preference and notification toggle. |

### Alarm Hive Serialization Schema

Each alarm stored in `smart_alarm_alarms` uses the alarm's `id` as the key. The value is a Map serialized from `AlarmModel`:

```json
{
  "id": "c1f76d90-0f2c-11ed-861d-0242ac120002",
  "label": "Work Morning",
  "hour": 7,
  "minute": 30,
  "enabled": true,
  "repeatDays": [1, 2, 3, 4, 5],
  "createdAt": "2026-06-11T18:00:00.000Z",
  "updatedAt": "2026-06-11T18:30:00.000Z"
}
```

### Pending Sync Queue Schema

Each document in `smart_alarm_pending_sync` is serialized as:

```json
{
  "id": "c1f76d90-0f2c-11ed-861d-0242ac120002",
  "action": "create",
  "payload": {
    "id": "c1f76d90-0f2c-11ed-861d-0242ac120002",
    "label": "Work Morning",
    "hour": 7,
    "minute": 30,
    "enabled": true,
    "repeatDays": [1, 2, 3, 4, 5],
    "createdAt": "2026-06-11T18:00:00.000Z",
    "updatedAt": "2026-06-11T18:30:00.000Z"
  },
  "timestamp": "2026-06-11T18:30:05.000Z"
}
```

---

## 2. Remote Database Schema (Cloud Firestore)

Firestore is structured as a collection of users containing preferences and alarms.

### Path 1: User Document (Settings & Metadata)
- **Collection**: `/users`
- **Document ID**: `{userId}` (Firebase Auth UID)
- **Fields**:

```json
{
  "isDarkMode": true,
  "notificationsEnabled": true,
  "updatedAt": "2026-06-11T18:00:00.000Z"
}
```

### Path 2: Alarms Subcollection
- **Collection**: `/users/{userId}/alarms`
- **Document ID**: `{alarmId}` (UUID Generated Client-Side)
- **Fields**:

| Field Name | Firestore Type | Constraints | Description |
|---|---|---|---|
| `id` | String | Must match Document ID | Unique UUID for the alarm |
| `label` | String | Max 50 characters | Name/Label of the alarm |
| `hour` | Integer | `0 <= hour <= 23` | Hour in 24h format |
| `minute` | Integer | `0 <= minute <= 59` | Minute |
| `enabled` | Boolean | Required | Active state of the alarm |
| `repeatDays` | Array of Integer | ISO weekdays: `1` (Monday) to `7` (Sunday) | Days this alarm repeats |
| `createdAt` | Timestamp | Required | Creation timestamp |
| `updatedAt` | Timestamp | Required | Last modification timestamp |

---

## 3. JSON Serialization Code Contract

Serialization is coded manually (without `json_serializable` library helpers) inside `AlarmModel` to avoid code generation and dynamic typing warning/lint issues:

```dart
// AlarmModel to JSON converter
Map<String, dynamic> toJson() => {
      'id': id,
      'label': label,
      'hour': hour,
      'minute': minute,
      'enabled': enabled,
      'repeatDays': repeatDays,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
```
