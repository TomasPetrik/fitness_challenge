# Implementation Plan: Bluetooth Heart Rate Monitor Integration

## 1. Project Objective

Implement a Bluetooth Low Energy (BLE) heart rate monitoring feature in the existing Flutter application.

The application should be able to:

- Scan for nearby Bluetooth heart rate monitors.
- Discover compatible Polar and Garmin chest straps.
- Connect and disconnect from supported devices.
- Receive heart rate measurements in real time.
- Display the current heart rate (BPM).
- Display additional measurement information when supported.
- Show a live heart rate chart during a training session.
- Handle Bluetooth permissions, connection errors and device disconnections.
- Allow users to manage their paired or previously connected devices.

The initial implementation should focus on standard Bluetooth Heart Rate Service compatibility rather than manufacturer-specific integrations.

## 2. Architecture Requirements

Use **Feature-First Architecture**.

The implementation must follow the existing architectural conventions of the project wherever possible. Before making changes, inspect the existing application structure, state management solution, dependency injection, routing and coding conventions.

Do not introduce a second state management solution or duplicate existing infrastructure.

### Proposed folder structure

```text
lib/
├── core/
│   ├── bluetooth/
│   │   ├── bluetooth_constants.dart
│   │   ├── bluetooth_permissions.dart
│   │   └── bluetooth_exceptions.dart
│   ├── errors/
│   └── utils/
│
├── features/
│   └── heart_rate_monitor/
│       ├── data/
│       │   ├── datasources/
│       │   │   └── ble_heart_rate_datasource.dart
│       │   ├── models/
│       │   │   ├── heart_rate_measurement_model.dart
│       │   │   └── ble_device_model.dart
│       │   └── repositories/
│       │       └── heart_rate_repository_impl.dart
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── heart_rate_measurement.dart
│       │   │   └── heart_rate_device.dart
│       │   ├── repositories/
│       │   │   └── heart_rate_repository.dart
│       │   └── usecases/
│       │       ├── scan_for_devices.dart
│       │       ├── connect_to_device.dart
│       │       ├── disconnect_device.dart
│       │       ├── stream_heart_rate.dart
│       │       └── get_connection_state.dart
│       │
│       ├── presentation/
│       │   ├── screens/
│       │   │   ├── heart_rate_screen.dart
│       │   │   └── device_scan_screen.dart
│       │   ├── widgets/
│       │   │   ├── current_heart_rate_widget.dart
│       │   │   ├── heart_rate_chart.dart
│       │   │   ├── bluetooth_device_tile.dart
│       │   │   └── connection_status_widget.dart
│       │   └── state/
│       │       ├── heart_rate_state.dart
│       │       └── heart_rate_controller.dart
│       │
│       └── heart_rate_monitor_module.dart
│
└── ...
```

This structure is a proposal. Adapt it to the existing project conventions without creating unnecessary abstractions.

## 3. Bluetooth Technology

Use Bluetooth Low Energy (BLE).

First inspect the current dependencies and select a maintained Flutter BLE package compatible with the project's Flutter and Dart versions.

Prefer `flutter_blue_plus` if it is compatible with the project and its licensing and platform requirements are acceptable.

Avoid introducing multiple BLE libraries.

### Standard Bluetooth services

Use the standard Bluetooth Heart Rate Service.

- Heart Rate Service UUID: `180D`
- Heart Rate Measurement Characteristic UUID: `2A37`
- Body Sensor Location Characteristic UUID: `2A38`
- Device Information Service UUID: `180A`

The implementation should discover services and characteristics dynamically rather than assume that every device exposes exactly the same optional characteristics.

### Heart rate measurement

Subscribe to notifications from the Heart Rate Measurement characteristic.

Correctly parse the BLE measurement packet according to the Bluetooth Heart Rate Profile specification.

Support:

- 8-bit heart rate values.
- 16-bit heart rate values.
- Sensor contact detection when available.
- Energy Expended when available.
- RR-Interval values when available.

Do not assume that every sensor provides RR intervals or sensor contact information.

## 4. Domain Layer

The domain layer must remain independent of the BLE package.

Create the following entities.

### HeartRateDevice

Properties:

- deviceId
- name
- isConnected
- connectionState
- signalStrength (optional)

### HeartRateMeasurement

Properties:

- bpm
- timestamp
- sensorContactDetected (nullable)
- energyExpended (nullable)
- rrIntervals (optional list)

Use appropriate Dart types and immutable models.

### HeartRateRepository

Define an abstract repository with operations such as:

- scanForDevices()
- stopScan()
- connectToDevice(deviceId)
- disconnectDevice(deviceId)
- getConnectionState(deviceId)
- streamHeartRate(deviceId)

Use Streams for continuous measurement and connection updates.

The domain layer must not import or depend on the BLE package.

## 5. Data Layer

Implement the BLE datasource responsible for communication with the physical device.

Responsibilities:

- Check Bluetooth adapter state.
- Request or coordinate platform permissions.
- Scan for BLE devices.
- Filter devices that advertise the standard Heart Rate Service when possible.
- Discover services and characteristics.
- Connect to the selected device.
- Subscribe to heart rate notifications.
- Parse incoming measurement packets.
- Handle disconnections.
- Dispose of BLE subscriptions and resources correctly.

The datasource should expose clean application-level data and exceptions.

Do not expose package-specific BLE objects to the domain or presentation layers.

Handle:

- Bluetooth disabled.
- Permission denied.
- Scan timeout.
- Device not found.
- Connection timeout.
- Connection failure.
- Unsupported device.
- Missing Heart Rate Service.
- Notification subscription failure.
- Unexpected disconnection.

## 6. Presentation Layer

Follow the existing state management approach in the application.

The UI must not directly communicate with the BLE package.

Use the domain use cases through the feature controller or equivalent state management component.

### Heart Rate Screen

Implement a screen containing:

- Current BPM value.
- Device name.
- Bluetooth connection status.
- Connection and disconnection controls.
- Live heart rate chart.
- Average heart rate.
- Maximum heart rate.
- Training duration.
- Access to device selection.

### Device Scan Screen

Implement:

- Bluetooth adapter status.
- Scan button.
- Scanning indicator.
- List of discovered compatible devices.
- Device name and identifier.
- Connection status.
- Connect action.
- Empty state.
- Permission denied state.
- Error state.

### UI states

Model the states explicitly:

- Initial
- CheckingPermissions
- BluetoothDisabled
- Ready
- Scanning
- DevicesFound
- Connecting
- Connected
- ReceivingMeasurements
- Disconnected
- Error

Avoid using multiple unrelated boolean variables when a clear state model would be more appropriate.

## 7. Platform Configuration

### Android

Configure the required Bluetooth permissions according to the Android versions supported by the project.

Consider:

- BLUETOOTH_SCAN
- BLUETOOTH_CONNECT
- Legacy Bluetooth permissions for older Android versions where applicable.

Request runtime permissions when required.

Do not request location permission unless it is genuinely required by the selected Android version, BLE implementation or scanning approach.

### iOS

Configure the required Bluetooth usage description in Info.plist.

For example:

`NSBluetoothAlwaysUsageDescription`

Provide a clear explanation to users about why Bluetooth access is required.

Do not enable background Bluetooth modes unless background operation is explicitly implemented and justified.

## 8. Connection Lifecycle and Resource Management

Implement reliable connection lifecycle management.

Requirements:

- Prevent multiple simultaneous scans initiated by the same feature.
- Prevent duplicate connections to the same device.
- Cancel old subscriptions before creating new subscriptions.
- Handle unexpected disconnections.
- Release BLE resources when the feature is disposed.
- Avoid memory leaks.
- Avoid unnecessary widget rebuilds for every measurement.
- Handle app lifecycle changes appropriately.

Initially, support one connected heart rate monitor at a time.

Automatic reconnection may be implemented as a separate phase after basic connection handling is stable.

## 9. Training Session and Measurement History

After real-time measurement is working, implement an optional training session feature.

A session should record:

- Start timestamp.
- End timestamp.
- Duration.
- Average BPM.
- Maximum BPM.
- Minimum BPM.
- Measurement history.

Initially, store session data locally.

Do not send continuous heart rate measurements to the PetrikVPN backend unless explicitly required.

Consider privacy and data minimisation when storing or processing health-related information.

## 10. Testing Requirements

Implement unit tests for:

- BLE measurement packet parsing.
- 8-bit and 16-bit BPM parsing.
- Optional RR-Interval parsing.
- Repository behaviour.
- Use cases.
- State transitions.
- Connection errors.
- Disconnection handling.

Use mocked BLE datasource implementations for automated tests.

Do not require a physical heart rate monitor to run unit tests.

Add integration tests for real-device testing where practical.

## 11. Implementation Phases

Implement this feature incrementally.

### Phase 1 — Project Analysis

Before writing code:

1. Inspect the complete existing project structure.
2. Identify the current state management solution.
3. Identify dependency injection and routing conventions.
4. Inspect existing BLE-related dependencies.
5. Check supported Android and iOS versions.
6. Present a proposed implementation plan.
7. Identify files that need modification.

Do not modify existing code before completing this analysis.

### Phase 2 — BLE Foundation

1. Add the selected BLE dependency.
2. Configure Android and iOS permissions.
3. Implement Bluetooth adapter state handling.
4. Implement device scanning.
5. Identify compatible Heart Rate Service devices.
6. Display discovered devices.

At the end of this phase, scanning should work on a physical Android and iOS device.

### Phase 3 — Connection and Measurement

1. Implement device connection.
2. Discover the Heart Rate Service.
3. Subscribe to Heart Rate Measurement notifications.
4. Parse incoming measurements.
5. Expose a stream of HeartRateMeasurement entities.
6. Handle disconnects and errors.

At the end of this phase, the application should display live BPM values.

### Phase 4 — User Interface

1. Implement the device scan screen.
2. Implement the heart rate monitoring screen.
3. Display live BPM.
4. Implement connection status.
5. Implement a live chart.
6. Display average and maximum BPM.

### Phase 5 — Training Sessions

1. Implement session start and stop.
2. Record measurement history.
3. Calculate session statistics.
4. Store sessions locally.
5. Display session summaries.

### Phase 6 — Reliability and Optimisation

1. Test on physical Polar and Garmin devices.
2. Test Bluetooth disconnection and reconnection.
3. Test permission denial.
4. Test Bluetooth being disabled during a session.
5. Test app lifecycle behaviour.
6. Check memory usage and stream cleanup.
7. Verify iOS and Android compatibility.

## 12. Coding Standards

Follow senior-level Flutter and Dart development practices.

- Follow SOLID principles where appropriate.
- Use feature-first architecture.
- Keep domain logic independent of Flutter and external packages.
- Prefer composition over inheritance.
- Use immutable entities and state objects.
- Use dependency injection consistently with the existing project.
- Keep widgets focused and small.
- Extract reusable UI components into dedicated widget classes.
- Avoid unnecessary abstractions.
- Avoid business logic inside widgets.
- Avoid direct BLE package calls from UI components.
- Use descriptive naming.
- Document non-obvious Bluetooth protocol logic.
- Handle all expected errors explicitly.
- Keep null safety enabled.
- Run dart format, flutter analyze and relevant tests after implementation.

## 13. Cursor AI Execution Rules

Work incrementally. Do not implement all phases in one large change.

Before each phase:

1. Explain the planned changes.
2. List the files to be created or modified.
3. Explain architectural decisions.
4. Identify potential risks.

After each phase:

1. Summarise the implementation.
2. List created and modified files.
3. Run relevant tests and static analysis.
4. Fix any errors introduced by the implementation.
5. Identify remaining tasks.

Important restrictions:

- Do not refactor unrelated application features.
- Do not replace the existing state management solution.
- Do not introduce unnecessary dependencies.
- Do not duplicate existing services or utilities.
- Do not break existing VPN functionality.
- Do not invent BLE capabilities that a sensor does not support.
- Do not claim compatibility without testing on physical hardware.

Start with Phase 1 only. Wait for approval before implementing Phase 2.