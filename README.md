# StudyMate

**Student Task & Assignment Manager** — a local-first Flutter application that helps students
organize assignments, subjects, and deadlines, and track their study progress.

Mobile Dev Term 1 — Gen 11 · **Team 16**

**Team members:** Hem Eamsocheat and Samnang Rithybot

---

## Project status

| Milestone | Focus | Status |
|---|---|---|
| **M1 — Proposal** | Problem statement, target users, use case diagram, user stories, scope | Done |
| **M2 — Model, Service, Test** | Domain model, business logic with preconditions, unit tests | Done |
| **M3 — UI Specification** | User flows, wireframes, screen decomposition, reusable widgets | Done |
| **M4 — UI Implementation** | Flutter screens, navigation, local persistence, state management | Planned |

### User stories (from Milestone 1)

| ID | Story |
|---|---|
| **US-1** | Create an assignment (title and due date required) |
| **US-2** | View, edit, and delete an assignment (delete requires confirmation) |
| **US-3** | Manage academic subjects (add, rename, delete; unique non-empty names) |
| **US-4** | Update an assignment's status (pending ↔ completed) |
| **US-5** | Identify overdue and urgent assignments automatically |
| **US-6** | View a study progress dashboard (counts and completion percentage) |

Optional features (calendar view, search, filtering) are intentionally deferred until the core
application is complete.

---

## Current architecture

The repository currently contains the **domain core** of the application: the model layer, the
service layer, and their unit tests. The entry point runs a console demo. Flutter screens
and local storage are planned for Milestone 4.

```
lib/
├── main.dart                       # Console demo that exercises the services
├── model/                          # Domain classes (pure Dart, no Flutter imports)
│   ├── validation.dart             # Trim and validate required text
│   ├── student.dart                # Student owns subjects and assignments
│   ├── subject.dart                # Subject identity, owner and name
│   ├── assignment.dart             # Assignment details and completion status
│   ├── priority.dart               # Priority enum (low, medium, high)
│   ├── assignment_status.dart      # AssignmentStatus enum (pending, completed)
│   └── progress_summary.dart       # Calculated progress result (not an entity)
└── service/                        # Business operations and validation rules
    ├── subject_service.dart        # Add, rename, delete subjects
    ├── assignment_service.dart     # Create, edit, update status, delete assignments
    ├── deadline_service.dart       # Overdue / urgent classification
    └── progress_service.dart       # Completion statistics

test/
├── student_test.dart               # Ownership and reconstruction
└── service/                        # Unit tests mirroring lib/service/
    ├── subject_service_test.dart
    ├── assignment_service_test.dart
    ├── deadline_service_test.dart
    └── progress_service_test.dart
```

Dependencies point one way: **tests → services → models**. Models never depend on services, and
services hold no state; they operate on the `Student` they receive.

### Domain model

- **Entities:** `Student`, `Subject`, `Assignment`
- **Relationships:** `Student` composes `List<Subject>` and `List<Assignment>`; many `Assignment`s
  aggregate one `Subject`
- **Enumerations:** `Priority` (low, medium, high), `AssignmentStatus` (pending, completed)
- **Derived result:** `ProgressSummary` is calculated on demand by `ProgressService` from a
  student's assignments. It is not an entity and is not stored.

### Ownership and restoring records

Import each model directly, for example `model/student.dart` or `model/assignment.dart`.
Each model controls its own private fields. Renaming a subject or editing an assignment
requires the student who owns the stored record.

Use a stable, unique student ID. Store both `studentId` and subject ID for each subject
reference. Direct `Subject` construction requires `studentId`. Load subjects before assignments
or pass both lists to `Student`. The student copies the records, rejects foreign or missing
references, and links each assignment to its own subject instance. A rename updates every
linked assignment. Use the returned objects from add operations to observe future changes.

### Services and business rules

IDs are trimmed and case-sensitive. Subject IDs and assignment IDs are each unique
within a student. Blank IDs raise `ArgumentError`, while unknown or duplicate IDs raise
`StateError`. Names and titles are trimmed. Use the services to change records.
Student validates changes even when called directly and exposes read-only list views.
The future UI must ask for confirmation before calling `deleteAssignment`.

| Service | Operations | Key rules |
|---|---|---|
| `SubjectService` | `addSubject`, `renameSubject`, `deleteSubject` | IDs and names must be non-empty; IDs unique; names unique ignoring case; a subject that still has assignments cannot be deleted |
| `AssignmentService` | `createAssignment`, `editAssignment`, `updateStatus`, `deleteAssignment` | Title and ID required; IDs unique; the subject must belong to the same student; editing keeps the current status; unknown IDs raise an error |
| `DeadlineService` | `isOverdue`, `isUrgent`, `getOverdueAssignments`, `getUrgentAssignments` | Overdue = pending and due **before today**; urgent = pending and due **today or within two days**; completed assignments are never overdue or urgent; only the date matters, not the time of day |
| `ProgressService` | `calculateProgress` | Completion percentage = completed ÷ total × 100; 0% when there are no assignments |

---

## Tests

The project has **71 unit tests** under `test/`, covering normal, invalid, and
boundary scenarios.

```bash
flutter test
```

Examples of covered scenarios:

- restoring records, isolating input lists and rejecting cross-student references
- creating, editing, and deleting assignments with padded, blank or unknown IDs
- month and year transitions, including leap day
- duplicate and case-insensitive subject names
- deleting a subject that is still referenced by assignments
- overdue boundary (due yesterday vs. due today)
- urgent window boundary (today, +2 days, +3 days)
- completed assignments excluded from overdue and urgent lists
- 0% and 100% progress boundaries and recalculation after changes

---

## UI specification (Milestone 3)

Milestone 3 specifies the user interface **before writing Flutter code**:

- **User flows** — one flowchart per user story (US-1 to US-6), each with its error/alternative path
- **Wireframes** — one per screen, using basic shapes only
- **Combined flows** — each flow redrawn with wireframes and action-labelled arrows
- **Widget decomposition** — a widget tree for every screen
- **Reusable widgets** — shared components used on two or more screens

### Screens

| Screen | Purpose |
|---|---|
| `DashboardScreen` | Progress ring and counts, overdue and urgent sections |
| `AssignmentListScreen` | All assignments with subject filter and status chips |
| `AssignmentDetailScreen` | Assignment details, status toggle, edit and delete |
| `AssignmentFormScreen` | Create or edit an assignment |
| `SubjectListScreen` | Manage subjects |
| `SubjectFormScreen` | Add or rename a subject |
| `ConfirmationDialog` | Confirm deletion |

### Planned UI structure

```text
lib/
├── ui/
│   ├── theme/                      # Colours, typography, spacing tokens
│   ├── widgets/                    # Shared reusable widgets
│   ├── dashboard/
│   ├── assignments/
│   ├── subjects/
│   └── analytics/
├── model/                          # Existing domain classes
├── service/                        # Existing business logic
└── repository/                     # Local persistence (Milestone 4)
```

Reusable widgets: `AssignmentTile`, `PriorityBadge`, `SubjectChip`, `AppBottomNavigation`,
`AppButton`, `EmptyPlaceholder`.

---

## Getting started

### Prerequisites

- Flutter SDK with Dart 3.13.7 or later in the 3.x series

### Run the tests

```bash
flutter pub get
flutter analyze
flutter test
```

### Run the console demo

The current `lib/main.dart` demonstrates the service layer without a user interface:

```bash
dart run lib/main.dart
```

It creates a student, adds a subject, creates an assignment, checks urgency, and prints the
progress before and after completing the assignment.

---

## Roadmap

1. **Milestone 4 — UI implementation**
   - Build the screens specified in Milestone 3 under `lib/ui/`
   - Wire screens to the existing services
   - Add navigation between dashboard, assignments, and subjects
2. **Local offline storage**
   - Add a repository layer (for example `sqflite` or Hive) so data survives restarts
   - Keep the service API unchanged; the UI depends on services, not storage
3. **State management**
   - Introduce a lightweight state layer to keep the dashboard statistics in sync
   - Keep business rules in the service layer, not in widgets
4. **Optional features** (if time allows)
   - Calendar view, search, and filtering by priority or subject

---

## Team responsibilities

| Member | Responsibilities |
|---|---|
| **Hem Eamsocheat** | Database architecture and local data models; subject management module; assignment CRUD services; deadline analysis service; related unit tests |
| **Samnang Rithybot** | Dashboard UI implementation; progress summary service; assignment status interactions; optional calendar, search, and filtering; related tests and documentation |

Both members collaborate on integration, review, and final testing.
