---
name: Notes Application Design System
description: A Material 3 design system with dynamic color schemes, adaptive themes, and a consistent component style for an offline Flutter notes application.
colors:
  seed: "#5E4AE3"
  light-scheme: "Generated from the seed color"
  dark-scheme: "Generated from the seed color"
rounded:
  card: "20dp"
  field: "20dp"
  floating-action-button: "18dp"
  snackbar: "14dp"
spacing:
  input-padding: "18dp"
  card-margin: "0dp"
---

# Design System

## 1. Design Philosophy

**Creative North Star: "A simple space for capturing and keeping memories."**

The application follows a clean and consistent visual language built around Flutter's Material Design 3 system.

Its primary objective is to provide a comfortable environment for creating and managing personal notes without unnecessary visual complexity. The interface prioritizes readability, accessibility, and predictable interactions.

Rather than maintaining separate fixed color palettes for every component, the application uses a centralized theme configuration. This ensures that visual elements remain consistent throughout the application and adapt automatically to the selected appearance mode.

The design system is implemented through Flutter's native Material components and is configured in `AppTheme`.

## 2. Color System

### Primary Color

The application's primary seed color is:

**Purple / Indigo — `#5E4AE3`**

This color is defined once in the `AppTheme` class and serves as the foundation for generating the application's color schemes.

Both light and dark themes are generated using:

`ColorScheme.fromSeed(seedColor: _seed, brightness: brightness)`

This approach allows Flutter to calculate appropriate colors for backgrounds, text, buttons, surfaces, and other Material components.

### Semantic Color Roles

The interface uses the generated `ColorScheme` rather than assigning fixed colors to individual widgets.

Important color roles include:

- `primary`: Main interactive and emphasized elements.
- `onPrimary`: Foreground content displayed on primary-colored elements.
- `surface`: Main application background.
- `onSurface`: Primary text and icons displayed on surfaces.
- `surfaceContainerLow`: Subtle backgrounds for cards and input fields.
- `onSurfaceVariant`: Secondary text and supporting content.

### Light and Dark Appearance

The application provides three appearance options:

- System: Follows the device's current theme.
- Light: Uses the generated light color scheme.
- Dark: Uses the generated dark color scheme.

The selected mode is maintained through the `_mode` state in `NotesApp`, and changes are applied using Flutter's `MaterialApp.themeMode`.

**Color Consistency Rule:** All application screens should obtain their colors from `Theme.of(context).colorScheme`. Fixed color values should be reserved for elements that genuinely require a specific visual identity.

## 3. Typography

Typography follows Flutter's Material Design 3 text system.

The interface uses the platform's available font configuration and does not download additional fonts at runtime.

Recommended text styles include:

- `headlineMedium`: Main page introductions and prominent note titles.
- `titleLarge`: Note titles, section headings, and important labels.
- `titleMedium`: Secondary headings and card-related information.
- `bodyLarge`: Main note content and longer descriptions.
- `bodyMedium`: Supporting information and secondary text.
- `labelLarge`: Button labels and compact interface actions.

Font weights should establish a clear hierarchy between headings, regular content, and supporting information.

Text colors should use the semantic roles provided by the active color scheme to maintain sufficient contrast in both themes.

## 4. Layout and Spacing

The layout is based on a consistent spacing system and Flutter's native responsive layout capabilities.

### Component Spacing

- Input content padding: 18 logical pixels.
- Card outer margin: Zero by default.
- Main screen spacing: Determined by the individual screen layouts.
- Component spacing: Managed through Flutter layout widgets such as `Padding`, `SizedBox`, `Row`, and `Column`.

The application should maintain balanced spacing between sections while avoiding unnecessary empty areas.

### Responsive Behavior

Layouts should adapt to different Android screen sizes and text scaling settings.

Scrollable content should use Flutter's native scrolling widgets, while screen-level layout and keyboard insets should be managed through `Scaffold`, `SafeArea`, and appropriate scrollable containers.

Persian and other right-to-left content should use the appropriate text direction. Numerical coordinates should remain left-to-right for easier reading.

## 5. Shapes and Corner Radii

Rounded shapes are a consistent visual characteristic of the application.

The following corner radii are configured in `AppTheme`:

| Component | Corner Radius |
|---|---:|
| Cards | 20 logical pixels |
| Input fields | 20 logical pixels |
| Floating action button | 18 logical pixels |
| Snackbars | 14 logical pixels |

Cards use `RoundedRectangleBorder`, while text fields use `OutlineInputBorder`.

The focused input state displays a primary-colored border with a width of 1.5 logical pixels.

Other components retain their native Material Design shapes unless a specific customization is required.

## 6. Surfaces and Elevation

The application uses a subtle surface-based visual hierarchy instead of relying on heavy shadows.

### Cards

Cards are configured with:

- Zero elevation.
- `surfaceContainerLow` background color.
- Zero external margin.
- Rounded corners with a 20-pixel radius.

This creates a clean appearance while maintaining separation between individual content sections.

### Input Fields

Text fields use a filled appearance with `surfaceContainerLow` as their background color.

Their borders are normally invisible. When focused, a primary-colored outline indicates the active input state.

### Other Surfaces

Dialogs, menus, navigation elements, and other interactive components use Flutter's native Material behavior and state transitions.

No custom decorative shadow system is introduced.

## 7. Component Design

### Application Bar

The AppBar uses the active surface color and centered title alignment.

Its title typography is configured with:

- Font size: 20.
- Font weight: Bold (700).
- Foreground color: `onSurface`.

### Cards

Cards are designed to present note information in a compact and readable format.

Their background and shape are controlled centrally through `CardThemeData`, ensuring consistent styling throughout the application.

### Text Fields

Input fields use a filled background, rounded corners, and generous internal padding.

Focused fields receive a primary-colored outline to make the current editing position visually clear.

### Floating Action Button

The Floating Action Button uses the generated primary color for its background and `onPrimary` for its foreground.

Its rounded shape has an 18-pixel radius and follows the application's main action styling.

### Snackbars

Snackbars use floating behavior and rounded corners.

They provide feedback for completed actions, validation errors, and recoverable application failures.

### Theme Selection

The application supports system, light, and dark appearance modes.

Theme selection is maintained in the root application state and passed to the home screen through its `mode` and `onTheme` properties.

The active theme is applied globally through `MaterialApp`.

## 8. Interaction Principles

The application follows standard Material Design interaction patterns.

- Interactive elements should provide clear visual feedback.
- Primary actions should be visually distinguishable from secondary actions.
- Form fields should clearly communicate focus and validation states.
- Destructive operations should require appropriate confirmation.
- Unsaved changes should be protected against accidental navigation.
- Image and location attachments should remain optional.
- System navigation and Android Back behavior should remain consistent with platform conventions.

## 9. Accessibility and Usability

The interface should remain understandable and usable across different device configurations.

Important considerations include:

- Sufficient contrast in light and dark themes.
- Readable typography and support for system text scaling.
- Appropriate tooltips and semantic labels for icon-only actions.
- Correct handling of keyboard and system insets.
- Proper text direction for Persian content and numerical coordinates.
- Clear error messages and feedback for unavailable device features.

## 10. Design Implementation Rules

### Do

- Use the centralized `AppTheme.build()` configuration.
- Obtain component colors from the active `ColorScheme`.
- Prefer native Material 3 widgets.
- Maintain consistent corner radii and input styling.
- Support both light and dark appearance modes.
- Preserve the application's simple and consistent visual hierarchy.

### Don't

- Introduce unrelated fixed colors throughout individual screens.
- Override the global theme unnecessarily.
- Use excessive shadows or decorative visual effects.
- Make optional photos or GPS coordinates mandatory.
- Assume that a widget test verifies real camera or GPS hardware behavior.
- Replace native Android navigation and interaction patterns without a functional reason.

---

**Implementation Reference:** `lib/main.dart` and `lib/theme/app_theme.dart`

**UI Framework:** Flutter Material Design 3

**Theme Architecture:** Centralized, seed-based light and dark color schemes

**Primary Seed:** `#5E4AE3`