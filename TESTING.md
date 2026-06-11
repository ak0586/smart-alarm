# Testing Guide — Smart Alarm ⏰

This document outlines the testing strategy, tools, and practices for the **Smart Alarm** application.

---

## 1. Running Tests

To execute all automated tests, run the following command in the project root:

```bash
flutter test
```

To run a specific test file:

```bash
flutter test test/widget_test.dart
```

To generate a coverage report:

```bash
flutter test --coverage
# To view coverage in HTML format (requires lcov installed)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## 2. Testing Strategy

We separate testing into three levels:

```
                  +--------------------------------+
                  |      Integration Tests         | <-- E2E Flows on Devices
                  +--------------------------------+
                  |         Widget Tests           | <-- UI Components & Flows
                  +--------------------------------+
                  |          Unit Tests            | <-- Domain Logic & Reducers
                  +--------------------------------+
```

### Unit Tests
- **Target**: Domain Use Cases, Entities, Validation Logic, and Helpers.
- **Goal**: Verify logic and mathematical soundness.
- **Key Files**:
  - `lib/core/utils/validators.dart` (validation rules)
  - `lib/core/utils/alarm_time_utils.dart` (next alarm calculations)

### Widget Tests
- **Target**: Visual screens and reusable components (e.g. `AlarmCard`, `AppButton`).
- **Goal**: Ensure that user interactions trigger state transitions.
- **Key Mocks**: `MockRef` or Riverpod overrides to bypass actual network and native notifications.

### Integration Tests
- **Target**: End-to-end user flows (e.g. User logs in, creates an alarm, toggles it).
- **Goal**: Verify cross-feature compatibility on emulator/real device.

---

## 3. Mocking & Dependencies

Since we do not rely on automatic code generators, mocking is handled manually or using standard packages like `mocktail` or `mockito` in `test/`.

### Example: Mocking Alarm Repository in Unit Tests

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';
import 'package:smart_alarm/features/alarms/domain/repositories/alarm_repository.dart';

class MockAlarmRepository implements AlarmRepository {
  final Map<String, AlarmEntity> _db = {};

  @override
  Future<AlarmEntity> createAlarm(String userId, AlarmEntity alarm) async {
    _db[alarm.id] = alarm;
    return alarm;
  }

  @override
  Future<void> deleteAlarm(String userId, String alarmId) async {
    _db.remove(alarmId);
  }

  @override
  Stream<List<AlarmEntity>> watchAlarms(String userId) {
    return Stream.value(_db.values.toList());
  }

  // Define other overrides...
}
```

---

## 4. Test Code Guidelines

1. **AAA Pattern**: Follow *Arrange-Act-Assert* layout within test blocks.
2. **Deterministic Time**: Use mock time libraries (like `clock`) when testing alarm triggers to avoid flaky tests due to real-world calendar seconds passing.
3. **No Network Leakage**: Never hit real Firebase endpoints in tests. Override `Provider` configurations in the testing `ProviderScope`.
