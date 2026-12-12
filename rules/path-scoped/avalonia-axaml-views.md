---
paths:
  - "**/*.axaml"
  - "**/*.axaml.cs"
---

# Avalonia AXAML View Guidelines

**Scope:** `.axaml` and `.axaml.cs` files  — Views, Controls, Dialogs, and their code-behind.

## User-facing text speaks the ubiquitous language

The labels, dialog copy, and error messages in these views are part of the fproj's
[ubiquitous language](../universal/code-standards/007-ubiquitous-language.md) (DDD): use the *same* word the
code and domain use for a concept, not a UI-only term. When a concept is renamed, its on-screen text is
renamed with it.

## MVVM as the default pattern. 
Build according to the MVVM pattern unless there is a good reason not to


## Commands vs Event Handlers
- Prefer **command bindings** (`{Binding MyCommand}`) for user interactions
- Use **event handlers** when commands are impractical (e.g., `DoubleTapped`, focus management)
- When a command needs `Window.Close()`, declare it as a settable `IRelayCommand`/`IAsyncRelayCommand` on the ViewModel and wire it in code-behind after construction

## Custom UserControls
- Parent sets `DataContext="{Binding SubViewModel}"` on the control element
- The control's internal bindings resolve against the sub-ViewModel without needing `x:DataType`

## Layout Patterns
- `DockPanel` for top-level layout
- `StackPanel`/`Grid` for sections
- `Border` with `BorderBrush="Gray"` for visual section grouping
- `LayoutTransformControl` with `ScaleTransform` for DPI scaling on complex dialogs

## Resources & Styling
- No external stylesheet files — all styling is inline
- Shared spacing/margin constants go in `Window.Resources` as `<x:Double>` and `<Thickness>`:
  ```xml
  <Window.Resources>
      <x:Double x:Key="SectionSpacing">8</x:Double>
      <Thickness x:Key="SectionPadding">8</Thickness>
  </Window.Resources>
  ```
- Reference via `{StaticResource SectionSpacing}`
