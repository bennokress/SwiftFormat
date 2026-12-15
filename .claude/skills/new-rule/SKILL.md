---
name: new-rule
description: "Use when adding a new formatting rule to SwiftFormat. Guides through creating the rule file, tests, and examples. Covers rule implementation, test structure, and verification via Xcode MCP. Trigger on /new-rule or requests to add/create/implement a new SwiftFormat rule."
keywords: rule, new, add, create, swiftformat, formatting
---

# New Rule

Guides the implementation of a new formatting rule in SwiftFormat.

## Context7 References

| Library | Context7 ID | Use for |
|---------|-------------|---------|
| SwiftFormat | `/nicklockwood/swiftformat` | Rule APIs, formatter helpers, options |
| Swift DocC | `/swiftlang/swift-docc` | DocC article syntax, directives, formatting |

## Before You Start

**Read the helper files.** Before writing any rule, review the available APIs:

```bash
rg "^    (func|var) " Sources/Formatter.swift Sources/FormattingHelpers.swift Sources/ParsingHelpers.swift Sources/Declaration.swift
```

Many rules can be implemented using existing helpers. Before writing custom token parsing, verify no existing helper already does what you need.

## Workflow

### 1. Plan the rule

- Understand the formatting transformation the user wants
- Identify which tokens are involved
- Decide on a rule name (camelCase, descriptive)
- The file name is the rule name in PascalCase (e.g., `myRule` → `MyRule.swift`)

### 2. Create the rule file

Create `Sources/Rules/<RuleName>.swift`:

```swift
//
//  <RuleName>.swift
//  SwiftFormat
//

import Foundation

public extension FormatRule {
    /// Brief description of what the rule does
    static let <ruleName> = FormatRule(
        help: "Description shown in --help output."
    ) { formatter in
        // Rule implementation
        formatter.forEach(.<tokenType>) { i, token in
            // Process each matching token
        }
    } examples: {
        """
        ```diff
        - before code
        + after code
        ```
        """
    }
}
```

### 3. Create the test file

Create `Tests/Rules/<RuleName>Tests.swift`:

```swift
//
//  <RuleName>Tests.swift
//  SwiftFormatTests
//

import XCTest
@testable import SwiftFormat

final class <RuleName>Tests: XCTestCase {
    func test<Scenario>() {
        let input = """
            // input code
            """
        let output = """
            // expected output
            """
        testFormatting(for: input, output, rule: .<ruleName>)
    }

    func test<NoChangeScenario>() {
        let input = """
            // code that should not change
            """
        testFormatting(for: input, rule: .<ruleName>)
    }
}
```

### 4. Verify with Xcode MCP

Build and test through the Xcode MCP, as the global Xcode rule requires. Do not use `swift build` or `swift test`.

The order of these four steps matters, because a new rule only becomes real once the registry has been regenerated:

1. **Build the project.** Fix any errors and rebuild until the build succeeds. If the reported errors are not enough to work with, read the full build log.
2. **Run the rule's own tests**: test identifier `<RuleName>Tests` in the `SwiftFormatTests` target. Fix failures and re-run until they pass.
3. **Run `MetadataTests`** in the same target. It regenerates `RuleRegistry.generated.swift` and `Rules.md`. The first run fails with a message like "Updated rule registry. You can now re-run the test case." That is expected, so run it a second time, and then it passes.
4. **Run the rule's tests once more**, to confirm everything still works end-to-end after the registry changed.

### 5. Create DocC documentation

Create an article in `Sources/SwiftFormat.docc/<RuleName>.md` following the template in `.claude/skills/new-rule/RuleTemplate.md`.

Every rule article **must** follow this structure. Refer to `.claude/skills/new-rule/RuleTemplate.md` for the full template.

**Required sections (in order):**

| Section | Required | Notes |
|---------|----------|-------|
| Overview | Always | Description + autofix/lint-only indicator |
| Configuration | If rule has options | Table of `--option-name`, description, default |
| Limitations | If limitations exist | Use `> Important:` callout |
| Examples | Always | Basic usage + no-change case |

**Autofix indicator** — add one of these callouts in the Overview:

- Autofix rule: `> Tip: This rule supports **autofix**. Running SwiftFormat will automatically apply the formatting changes described below.`
- Lint-only rule: `> Note: This rule is **lint-only**. It reports violations but does not automatically modify code, because the intended fix may be ambiguous.`

**Configuration section** — if the rule declares `options:` in its `FormatRule` initializer, document each option:

```markdown
## Configuration

| Option | Description | Default |
|--------|-------------|---------|
| `--option-name` | What the option controls. | `defaultValue` |
```

Options are declared via `options: ["option-name"]` and accessed in the rule via `formatter.options.propertyName`. See `Sources/OptionDescriptor.swift` for how options map to `FormatOptions` properties.

**DocC features to use where appropriate:**

| Directive / Syntax | When to use |
|--------------------|-------------|
| `> Tip:` | Autofix indicator, useful configuration advice |
| `> Note:` | Lint-only indicator, non-obvious behavior |
| `> Important:` | Warn about limitations or edge cases |
| Code blocks with language | All examples (`swift`, `diff`) |

After creating the article, update `Sources/SwiftFormat.docc/CustomRules.md` in **two places**:

**a) Add a link under the `### Rules` topic group** (alphabetically sorted):

```markdown
### Rules

- ``FormatRule/ruleName``
```

**b) Add the rule to the configuration code block** in the `## Configuration` section. Insert `--enable <ruleName>` in alphabetical order among the existing entries. If the rule has options with non-default values you recommend, add `--option-name value` lines directly below the `--enable` line:

```
# Custom Rules
--enable existingRule
--enable newRule
--new-rule-option recommendedValue
--enable otherExistingRule
```

The code block must always remain sorted alphabetically by rule name.

## Rule Implementation Best Practices

| Practice | Details |
|----------|---------|
| Minimal changes | Only modify tokens when an actual change is needed |
| Preserve comments | Prefer preserving code as-is if updating would require removing comments |
| Use Formatter APIs | Never manipulate token arrays directly |
| Use traversal helpers | Never use raw index loops (`while i < count`) |
| Keep it simple | Write as little code as possible |
| Local helpers | Define helpers in extensions on `Formatter` at the bottom of the rule file, marked `internal` |

### Key Formatter APIs

**Token iteration:**
- `formatter.forEach(.<tokenType>) { i, token in }` — iterate matching tokens
- `formatter.forEachToken { i, token in }` — iterate all tokens

**Token navigation:**
- `formatter.index(of: .nonSpaceOrCommentOrLinebreak, after: i)` — find next meaningful token
- `formatter.index(of: .keyword("func"), before: i)` — find previous keyword
- `formatter.endOfScope(at: i)` — find matching closing delimiter
- `formatter.startOfLine(at: i)` / `formatter.endOfLine(at: i)`

**Token manipulation:**
- `formatter.insert(.space(" "), at: i)` — insert token
- `formatter.removeToken(at: i)` — delete token
- `formatter.replaceToken(at: i, with: .keyword("let"))` — replace token

## Test Guidelines

| Guideline | Details |
|-----------|---------|
| Use `testFormatting` helper | Always, never write custom formatting assertions |
| Multi-line string literals | Always use `"""` for input/output |
| No output = no change | Omit `output` parameter when input should remain unchanged |
| Multiple rules | Use `rules: [.myRule, .otherRule]` to test interactions |
| Exclude conflicts | Use `exclude: [.someRule]` only if a test would fail otherwise |
| Coverage | Several scenarios covering different cases, not exhaustive |

## Checklist

- [ ] Rule file created in `Sources/Rules/`
- [ ] Rule follows the `FormatRule` extension pattern
- [ ] Examples provided in the `examples:` closure (diff format)
- [ ] Test file created in `Tests/Rules/`
- [ ] Tests cover: basic transformation, no-change cases, edge cases
- [ ] Project builds
- [ ] Rule tests pass
- [ ] MetadataTests run (twice) to regenerate registry
- [ ] Rule tests pass again after registry regeneration
- [ ] DocC article created in `Sources/SwiftFormat.docc/`
- [ ] Article includes autofix or lint-only indicator in Overview
- [ ] Article includes Configuration section (if rule has options, omit otherwise)
- [ ] Article includes Limitations section (if any, omit otherwise)
- [ ] Article includes Examples section
- [ ] Article linked in `CustomRules.md` topic group (alphabetically sorted)
- [ ] Rule added to configuration code block in `CustomRules.md` (alphabetically sorted, with recommended options if applicable)
- [ ] Code reviewed for simplicity and best practices

## Notes

- Do NOT modify `Rules.md` directly — it is auto-generated by MetadataTests
- Do NOT modify `RuleRegistry.generated.swift` directly — it is auto-generated by MetadataTests
- `RuleRegistry.generated.swift` maps rule names to rule instances and is regenerated by scanning `Sources/Rules/`
- The rule name is derived from the filename: `MyRule.swift` → `myRule`
