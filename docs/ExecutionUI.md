# Execution UI

The D365OS execution UI is a presentation layer over approved local engines. Milestone 20.5 refines information architecture and visual hierarchy without changing engine decisions, repositories, persistence, permissions, or synchronization.

## Flow

```text
Core engine providers
  -> ExecutionDashboardController
  -> Riverpod presentation state
  -> ApplicationShellPage and authenticated secondary routes
```

Widgets do not query SQLite directly. Task state changes continue through `ExecutionDashboardController` and the existing repositories.

## Primary Navigation

The authenticated bottom navigation contains exactly five state-preserving destinations:

- Home: greeting, mission hero, next best action, compact daily progress, critical tasks, and a full-plan action.
- Plan: journey, mission details, execution summary, routines, complete task list, and plan guidance.
- Health: Movement, Hydration, Sleep, Smoking, Vitals, Measurements, Nutrition, and Recovery groups.
- Progress: Transformation, Discipline, Recovery, Insights, and the Reports shortcut using Visualization Engine components.
- More: Workout, Nutrition, Appearance, Recovery, Reports, Review, Notifications, Settings, Future, Health Connect Status, and About.

Detailed domain workflows remain on their authenticated routes. The More destination keeps secondary tools discoverable without crowding daily navigation.

## Home Disclosure

Home is optimized for the next decision. It shows critical pending work first and hides the complete task/routine detail by default. Users can expand all tasks in place or select View Full Plan. The mission hero includes priority, phase, journey day, and expected completion when available.

## Secondary Surfaces

- Settings groups Security, Notifications, Health, Appearance, System, and About.
- Review groups History, Corrections, Audit, Integrity, and Search/filter controls.
- Health Connect Status remains the approved permission, source, and synchronization surface.
- Future is an explicit boundary surface and does not activate unapproved capabilities.

## Visual and Accessibility Rules

- Material 3 and project theme tokens remain authoritative.
- Semantic colors communicate neutral, success, caution, warning, and danger states.
- Loading uses stable semantic skeletons instead of nested or flickering spinners.
- Content widths are constrained on wide displays; grids collapse on phone widths.
- Text must remain visible at supported accessibility scaling and interactive controls retain usable targets and labels.

## Verification

```powershell
flutter test test\features\execution_ui_test.dart
flutter test test\features\ux_refinement_ui_test.dart
flutter analyze
flutter test
flutter build apk --debug
```

Milestone 20.5 adds no domain engine, scoring formula, schema migration, dependency, cloud service, analytics, wearable adapter, or AI behavior.
