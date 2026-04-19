---
name: improving-test-coverage
description: Use after executing-plans to analyze code for edge cases and branches, adding unit tests to achieve 100% coverage with good test practices
---

# Improving Test Coverage

## Overview

Systematically analyze implemented code for untested edge cases, branches, and error paths. Add comprehensive unit tests following TDD principles to achieve 100% coverage where possible.

**Core principle:** Every branch, every edge case, every error path deserves a test.

**Announce at start:** "I'm using the improving-test-coverage skill to ensure comprehensive test coverage."

## Machine-Readable Session Tags

For external tooling, improving-test-coverage sessions MUST be explicitly delimited with these exact tags:

- Start tag: `<IMPROVING_TEST_COVERAGE_START>`
- End tag: `<IMPROVING_TEST_COVERAGE_END>`

Rules:
- Emit `<IMPROVING_TEST_COVERAGE_START>` in the first response before coverage analysis.
- Emit `<IMPROVING_TEST_COVERAGE_END>` in the final response after all coverage tests are complete.
- Put each tag on its own line with no extra characters on that line.
- Emit each tag exactly once per coverage session.

## When to Use

**Always after:**
- executing-plans completes all implementation tasks
- Initial feature tests pass
- Before verification-before-completion

**Purpose:**
- Catch edge cases missed during initial implementation
- Test error paths and boundary conditions
- Achieve comprehensive coverage for maintainability
- Prevent future regressions

## The Process

### Step 1: Generate Coverage Report

Run the project's coverage tool to establish baseline:

```bash
# Node.js/Jest
npm test -- --coverage

# Python/pytest
pytest --cov=src --cov-report=term-missing

# Go
go test -coverprofile=coverage.out ./...
go tool cover -func=coverage.out

# Java/Maven
mvn test jacoco:report
```

**Analyze output:**
- Identify files with < 100% coverage
- Note uncovered line ranges
- Prioritize critical paths (auth, data validation, business logic)

### Step 2: Analyze Code for Missing Tests

For each file with gaps, systematically check:

**Branch Coverage:**
- [ ] Every `if/else` branch tested
- [ ] Every `switch/case` tested (including default)
- [ ] Ternary operators tested for both outcomes
- [ ] Short-circuit logic tested (&&, ||)

**Edge Cases:**
- [ ] Empty inputs (empty string, empty array, null, undefined)
- [ ] Boundary values (0, -1, max int, min int)
- [ ] Single-item collections
- [ ] Large inputs (stress test limits)
- [ ] Invalid types or formats

**Error Paths:**
- [ ] Exception throwing tested
- [ ] Error handling tested
- [ ] Network failures (timeouts, connection errors)
- [ ] File system errors (missing files, permissions)
- [ ] Database errors (connection loss, constraint violations)
- [ ] Validation failures
- [ ] Unhandled promise rejections
- [ ] Callback errors
- [ ] Resource cleanup on error (connections, file handles, locks)

**State Transitions:**
- [ ] Initial state
- [ ] Valid transitions
- [ ] Invalid transitions
- [ ] Final/terminal states

**Performance Considerations:**
- [ ] Large dataset handling (O(n²) algorithms, memory usage)
- [ ] Timeout scenarios for long-running operations
- [ ] Resource exhaustion (memory leaks, connection pools)
- [ ] Concurrent access patterns (race conditions, deadlocks)
- [ ] Cache behavior (hits, misses, invalidation)

### Step 3: Write Missing Tests Using TDD

**CRITICAL:** Follow TDD discipline even for coverage tests.

For each identified gap:

1. **RED**: Write test for uncovered case
2. **Verify RED**: Run test, confirm it fails correctly
3. **GREEN**: If code handles it, test should pass; if not, implement handling
4. **Verify GREEN**: Run test, confirm it passes
5. **REFACTOR**: Clean up if needed

**Progress Format:**
```
Coverage gap 1/5: Test empty input for parseUser()
[Write test → Verify RED → Implement if needed → Verify GREEN]
✓ Coverage gap 1/5 complete
```

### Step 4: Verify Coverage Improvement

After adding tests, re-run coverage:

```bash
# Run coverage tool again
npm test -- --coverage
```

**Compare:**
- Baseline coverage: X%
- Current coverage: Y%
- Improvement: +Z%

**Target:**
- Critical paths: 100%
- Overall: 90%+ where feasible
- Document any intentional gaps

### Step 5: Transition to Verification

After coverage improvements complete:
- Announce: "I'm using the verification-before-completion skill to verify all tests pass."
- **REQUIRED SUB-SKILL:** Use superpowers:verification-before-completion
- Follow that skill to prove work is complete with evidence

## Good Test Practices

### Test Quality Checklist

**Each test should:**
- [ ] Test one specific behavior or edge case
- [ ] Have a clear, descriptive name
- [ ] Be independent (no shared state)
- [ ] Use real code (avoid mocks unless unavoidable)
- [ ] Assert on behavior, not implementation details

### Common Coverage Gaps

| Gap Type | Example | Test Needed |
|----------|---------|-------------|
| **Null/Empty** | `if (arr.length > 0)` | Test with empty array |
| **Boundaries** | `if (x > 100)` | Test x=100, x=101, x=99 |
| **Error Paths** | `try/catch` | Test exception thrown |
| **Early Returns** | `if (!valid) return` | Test invalid case |
| **Default Cases** | `switch/default` | Test unexpected value |
| **Async Errors** | `await fetch()` | Test network failure |
| **Unhandled Errors** | Promise without `.catch()` | Test rejection handling |
| **Resource Cleanup** | `finally` block | Test cleanup on error |
| **Performance** | Loop over large array | Test with 10k+ items |

### Anti-Patterns to Avoid

**Don't:**
- Write tests just to hit coverage numbers (test behavior, not lines)
- Test implementation details (test public API)
- Mock everything (prefer real code)
- Write brittle tests (avoid testing exact internal calls)
- Skip error paths (errors are behaviors too)

**Do:**
- Test edge cases that could cause bugs
- Test error handling thoroughly
- Test boundary conditions
- Test state transitions
- Test integration points

## Common Review Comments

While analyzing code for coverage, also check for these common issues:

### Code Complexity
- [ ] **Could this be a helper function?** - If a function has multiple responsibilities or complex logic blocks, consider extracting helper functions to reduce complexity
- [ ] **Is this function too long?** - Functions > 50 lines often benefit from decomposition
- [ ] **Too many parameters?** - Functions with > 4 parameters may need refactoring
- [ ] **Nested conditionals?** - Deep nesting (> 3 levels) reduces readability

**When you identify complexity issues:**
1. Note the issue in your analysis
2. Suggest specific helper function extractions
3. Add tests for both the original function AND the helper
4. Refactor after tests are in place (keep tests green)

### Example: Complexity Reduction

**Before (complex):**
```javascript
function processOrder(order) {
  if (order.items.length > 0) {
    let total = 0;
    for (const item of order.items) {
      if (item.discount) {
        total += item.price * (1 - item.discount);
      } else {
        total += item.price;
      }
    }
    if (order.coupon) {
      total *= (1 - order.coupon.value);
    }
    return total;
  }
  return 0;
}
```

**After (helper functions):**
```javascript
function calculateItemPrice(item) {
  return item.discount 
    ? item.price * (1 - item.discount)
    : item.price;
}

function applyCoupon(total, coupon) {
  return coupon ? total * (1 - coupon.value) : total;
}

function processOrder(order) {
  if (order.items.length === 0) return 0;
  
  const subtotal = order.items.reduce(
    (sum, item) => sum + calculateItemPrice(item), 
    0
  );
  return applyCoupon(subtotal, order.coupon);
}
```

**Benefits:**
- Each function has single responsibility
- Easier to test in isolation
- More readable and maintainable
- Better coverage granularity

## When to Stop and Ask

**STOP immediately when:**
- Coverage tool not available or not configured
- Unsure how to test a specific case
- Test requires complex mocking (may indicate design issue)
- Coverage gap is in generated/vendor code
- Hitting diminishing returns (95%+ coverage, remaining gaps are trivial)
- Identified complexity issues that need architectural discussion

**Ask for guidance rather than:**
- Skipping tests
- Writing poor-quality tests for coverage
- Over-mocking to make tests pass
- Making large refactoring changes without approval

## Example: Coverage Analysis

**Initial coverage report shows:**
```
src/auth/validator.js: 75% coverage
  Lines 23-25: not covered (error path)
  Lines 45-48: not covered (edge case)
```

**Analysis:**
- Line 23-25: Exception thrown for invalid token format
- Line 45-48: Early return for expired token

**Missing tests:**
1. Test invalid token format throws error
2. Test expired token returns error

**Implementation:**
```javascript
// Coverage gap 1/2: Test invalid token format
test('throws error for malformed token', () => {
  expect(() => validateToken('not-a-jwt')).toThrow('Invalid token format');
});

// Coverage gap 2/2: Test expired token
test('returns error for expired token', () => {
  const expiredToken = createToken({ exp: Date.now() - 1000 });
  const result = validateToken(expiredToken);
  expect(result.error).toBe('Token expired');
});
```

## Integration

**Called by:**
- executing-plans (after all implementation tasks complete)

**Calls:**
- test-driven-development (for each coverage gap)
- verification-before-completion (after coverage improvements)

**Workflow position:**
```
executing-plans
  ↓
improving-test-coverage (NEW)
  ↓
verification-before-completion
  ↓
safe-pilot-committing
  ↓
finishing-a-development-branch
```

## Remember

- Coverage is a means, not an end (test behaviors, not lines)
- Follow TDD even for coverage tests (RED-GREEN-REFACTOR)
- Report progress for each coverage gap (Gap N/M format)
- Prioritize critical paths over trivial getters/setters
- 100% coverage is ideal, 90%+ is excellent, document intentional gaps
- Stop when blocked, ask for guidance
- Quality over quantity (good tests that catch bugs > tests that hit numbers)

## Completion Criteria

Before transitioning to verification-before-completion:
- [ ] Coverage report generated
- [ ] All identified gaps analyzed
- [ ] Tests written for critical paths and edge cases
- [ ] All new tests follow TDD cycle (RED-GREEN)
- [ ] Coverage improved measurably
- [ ] No test anti-patterns introduced
- [ ] Unhandled error cases identified and tested
- [ ] Performance considerations reviewed
- [ ] Code complexity issues noted (helper function opportunities)
