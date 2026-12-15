# ``SwiftFormat/FormatRule/ruleName``

@Metadata {
    @TitleHeading("Rule")
}

One-sentence summary of what the rule does.

## Overview

Detailed description of the formatting behavior this rule enforces. Explain the motivation — why does this rule exist and what problem does it solve?

> Tip: This rule supports **autofix**. Running SwiftFormat will automatically apply the formatting changes described below.

<!-- Replace with the following if the rule is lint-only: -->
<!-- > Note: This rule is **lint-only**. It reports violations but does not automatically modify code, because the intended fix may be ambiguous. -->

## Configuration

<!-- Omit this entire section if the rule has no options -->

| Option | Description | Default |
|--------|-------------|---------|
| `--option-name` | What the option controls. | `defaultValue` |

<!-- Example:
| Option | Description | Default |
|--------|-------------|---------|
| `--property-types` | How property type declarations are handled. | `infer-locals-only` |
| `--preserved-property-types` | Property types to preserve as written. | (none) |
-->

## Limitations

<!-- Omit this entire section if there are no limitations -->

> Important: Describe any known limitations, edge cases where the rule may not apply, or scenarios where the rule intentionally does not trigger.

## Examples

### Basic Usage

The rule transforms this:

```swift
// non-conforming code before formatting
```

Into this:

```swift
// conforming code after formatting
```

### Already Conforming Code

Code that already conforms is left unchanged:

```swift
// code that is already correctly formatted
```

<!-- Add more example sections as needed to cover different scenarios -->
