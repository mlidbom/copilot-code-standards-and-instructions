---
paths:
  - "specifications/**/*.cs"
  - "**/*.Specifications/**/*.cs"
  - "test/**/*.cs"
  - "**/*.Tests/**/*.cs"
---

# C# Specifications (Test) Code Conventions for all repositories

## Preferred Style: BDD-Style Specifications

The preferred way to write specifications is **BDD-style nested specification classes** using `[XF]` (ExclusiveFact).
Many existing specifications don't yet follow this style, but all new specifications should.

**When adding specifications to an existing specification class that uses the older flat style:**
- If it's relatively easy, refactor the existing specifications in that class to BDD-style nested structure, then add the new specifications in that structure.
- If refactoring would be complex or risky, create a new specification class using BDD-style structure for the new specifications instead.
- Do NOT add new specifications to the old flat structure — this only adds to the technical debt

**A flat class without shared setup isn't the older style.** When its specifications build on no setup that they share, flat is
its right shape: nesting would only categorize, which is what [folders and namespaces](#foldersnamespaces-vs-nested-classes) are
for. Add to it as it is.

## Black-box (integration) specifications, not unit tests
Specifications should verify that things **actually work correctly together**. They are **not** unit tests
- No mocking frameworks — use real implementations with the real DI container.
- Use conditional wiring when setting up the DI container to inject test doubles for dependencies that we cannot get to work in the tests. All production components that can work in tests SHOULD be used in the tests, not be replaced by test doubles.
- No direct constructor calls to domain services — resolve everything through the container.
- We want to verify the real wiring, not just isolated units. If a specification can't reach something through the container, that's a design signal — fix the design, not the visibility.
- Use or create base classes that handle setup and teardown and provide helper methods for resolving services, creating test data, and other common tasks. This keeps the specifications focused on the behavior being specified, not on the mechanics of setting up tests.

**CRITICAL rules:**
- **Resolve components from the DI container** Do not construct services directly or duplicate the wiring logic in tests.
- **Never make constructors, fields, or methods public just so tests can access them.** If a test can't reach something through the container, that's a design signal — fix the design, not the visibility.
- **Don't duplicate initialization details in tests.** Manually wiring up a component's dependencies in a test is fragile: it breaks when we refactor internals even though the domain code is correct, and it silently diverges from the real wiring over time.



### Goal: specification fnames alone must fully describe the expected behavior.

**The single most important rule:** Reading *only* the specification fnames — from namespace through nested classes to the method's sname — must be enough to correctly implement the specified behavior. No one should need to read the test code to understand what is being specified. If you cannot implement the behavior from the fname alone, the fname is wrong.

Those fnames are written in the fproj's [ubiquitous language](../universal/code-standards/007-ubiquitous-language.md) (DDD) — the *same* words the production code and domain use for each concept, never a test-only synonym. A spec that calls a `preview` a "tile" fractures the language exactly as a mis-named type does, and a renamed concept is not done until its specs speak the new word too (snames, folders, and locals).

This means every sname must be **precise and concrete**, not vague or generic:
- Bad: `returns_value_when_predicate_is_true` — What value? True about what? You can't implement anything from this.
- Good: `returns_the_piped_value_when_the_predicate_passes` — Now you know exactly what to return and when.
- Bad: `with_default_message` — Default message of what? Is something being passed?
- Good: `called_with_only_a_predicate` — Now you know which overload is being specified.
- Bad: `works_with_type_changing_transformations` — "works" says nothing.
- Good: `supports_type_changing_transformations` — Clear capability statement.

There is no rigid structural template to follow — no required AAA shape, no mandatory "Given/When/Then" vocabulary. Any sentence structure works as long as the result reads like a specification and the code is simple, clean, and actually does what the spec line says.

Example spec lines:
- `Specifications.Contracts.AssertionMethods.NotNull.Throws_when_argument_is.null_string`
- `Specifications.UserAccounts.Registration.When_a_user_attempts_to_register.with_valid_data.registration_succeeds`
- `Specifications.Sql.TeventStore.ReadOrder.Parsing.after_calling_ToString.and_converting_back_to_ReadOrder.the_value_is_identical_to_the_original_value`

### How it works

Specifications are organized using **namespaces/folders** and/or **nested classes**. 
Each nested class inherits from its parent, and, often, each level's **constructor** performs that level's setup, building upon the parent's setup. 
Note that there is no requirement that each level has a constructor, a `AssertionMethods.NotNull.Throws_when_called_with.null_string` where NotNull is the root of the nested classes is perfectly fine for specifying the behavior of a method and will probably have zero setup. 
Specifications declared at a level assert the outcome of the accumulated context.

### Complete example

```csharp
using Compze.Must;
using Compze.xUnitBDD;

namespace OurApplication.Specifications.UserAccounts.Registration;

public class When_a_user_attempts_to_register : SomeSpecificationBaseClass
{
   readonly IUserRegistrar _userRegistrar = ResolveService<IUserRegistrar>();

   public class with_invalid_email : When_a_user_attempts_to_register
   {
      public class that_is_missing_the_at_sign : with_invalid_email
      {
         readonly RegistrationResult _registrationResult;
         public that_is_missing_the_at_sign() => _registrationResult = _userRegistrar.Register("johndoe.com", "Secret123!");

         [XF] public void registration_is_rejected()  => _registrationResult.Succeeded.Must().BeFalse();
         [XF] public void error_mentions_email()       => _registrationResult.Error.Must().Contain("email");
      }

      public class that_is_empty : with_invalid_email
      {
         readonly RegistrationResult _registrationResult;
         public that_is_empty() => _registrationResult = _userRegistrar.Register("", "Secret123!");

         [XF] public void registration_is_rejected()  => _registrationResult.Succeeded.Must().BeFalse();
         [XF] public void error_mentions_required()    => _registrationResult.Error.Must().Contain("required");
      }
   }

   public class with_valid_data : When_a_user_attempts_to_register
   {
      readonly RegistrationResult _registrationResult;
      public with_valid_data() => _registrationResult = _userRegistrar.Register("john@doe.com", "Secret123!");

      [XF] public void registration_succeeds()       => _registrationResult.Succeeded.Must().BeTrue();
      [XF] public void a_confirmation_email_is_sent() => _registrationResult.ConfirmationEmailSent.Must().BeTrue();
      [XF] public void the_user_id_is_assigned()      => _registrationResult.UserId.Must().NotBe(Guid.Empty);
   }
}
```

This produces a readable specification tree in Test Explorer:

```
OurApplication
└── Specifications
    └── UserAccounts
        └── Registration
            └── When_a_user_attempts_to_register
                ├── with_invalid_email
                │   ├── that_is_missing_the_at_sign
                │   │   ├── registration_is_rejected
                │   │   └── error_mentions_email
                │   └── that_is_empty
                │       ├── registration_is_rejected
                │       └── error_mentions_required
                └── with_valid_data
                    ├── registration_succeeds
                    ├── a_confirmation_email_is_sent
                    └── the_user_id_is_assigned
```

### Key rules for specifications

- **Use `[XF]`**, not `[Fact]`: `[Fact]` causes inherited specifications to re-run in every descendant, which only an
  abstract base's facts that every derived class must run want (see [Specification Attributes](#specification-attributes)).
- **Class snames describe context** using lowercase with underscores: `with_invalid_email`, `that_is_empty`, `After_adding_entity`.
- **Method snames describe expected behavior** using lowercase with underscores: `registration_is_rejected`, `error_mentions_email`.
- **Each nested class inherits from its parent** to gain access to shared setup.
- **Each level's constructor is the "act"** — it performs that level's specific setup.
- **Specifications at each level are only assertions** — single-expression `=>` bodies calling `Must()`.
- **Split large specifications** across partial class files using dot-separated naming: `Specification.Step1.Step2.cs`.

### Folders/namespaces vs. nested classes

Use the right tool for each level in the spec path:

- **Folders/namespaces** = categorization ("what area are we specifying?"). No executable context — just organization.
- **Nested classes** = accumulated context ("given this setup, what happens next?"). Each level's constructor builds on the parent's state.

**If a nesting level has no constructor body** (or its constructor doesn't build on the parent's state), it's just categorization — use a folder/namespace instead. This keeps files small, reduces indentation depth, and makes navigation easier.

Example: `Specifications.Contracts.AssertionMethods.NotNull` is all namespace/folder (categorization), then `ThrowsWhenCalledWith` is a nested class (shared setup context), and `null_string` is the specification method (specific case).

### File & namespace organization

- **One root-level specification class per file.** The file name must match the root class's sname: `When_a_user_attempts_to_register.cs` contains `public class When_a_user_attempts_to_register`.
- **Use namespace hierarchy to build readable spec lines.** The full path from namespace through nested classes to specification method should read as a coherent specification sentence. Use subdirectories matching namespace segments.
  - Good: `Specifications.UserAccounts.Registration.When_a_user_attempts_to_register.with_valid_data.registration_succeeds`
  - Bad: `Specifications.When_a_user_attempts_to_register.with_valid_data.registration_succeeds` (too flat — what domain area?)
- **Group related spec files** under a shared namespace/directory when they cover a cohesive feature area.

### Naming accuracy

The fnames are the specification — they must precisely match reality:

- **Class snames must describe the actual setup**, not an idealized or generalized version. If the constructor registers with an email missing the `@` sign, say `that_is_missing_the_at_sign`, not `with_bad_format`. If it sets up both an invalid email and a weak password, don't call it `verifying_validation` — call it `with_invalid_email_and_weak_password`.
- **Specification method snames must describe what is actually asserted.** If the assertion checks that both email and password errors are returned, don't name it `email_error_is_returned` — name it `both_validation_errors_are_returned`.

## Framework & Base Class

- **xUnit v3** is the test framework.

## Specification Attributes

| Attribute | Purpose |
| --- | --- |
| `[XF]` | **Exclusive Fact — the default for new specifications.** Only runs in the declaring class (not inherited), enabling BDD-style nested inheritance. |
| `[Fact]` / `[Theory]` | Standard xUnit — only for simple utility-level specifications that don't use nesting. |
| `[Fact]` in an abstract base class | For facts every derived class must run, such as a contract each implementation is held to: each derived class runs them, where an `[XF]` there would run in none. |

## Assertions

Use the custom **`Must`** assertion library — not xUnit `Assert` or FluentAssertions:

```csharp
value.Must().Be(expected);
value.Must().NotBeNull();
collection.Must().HaveCount(5);
words.Must(it => !it.Contains("は雨だ"));
```

A failing assertion's message shows its own source text and the serialized state of the value it asserts on, so **the
subject you pick and the assertion you write are the failure message.** In order of preference:

1. **A built-in assertion that fits:** `Be`, `DeepEqual`, `SequenceEqual`, `Contain`, `HaveCount`, `BeGreaterThan`
   and the rest. Each is there because its message is better for its case, such as `Be`'s diff.
2. **Otherwise a one-line predicate, on the value whose state explains a failure.**
   `words.Must(it => !it.Contains("は雨だ"))` fails showing the predicate and every word. In the middle of a chain, the same
   check is `Satisfy`; before Compze.Must 0.18.0-alpha, only `Satisfy` makes it. So a missing
   built-in, such as `NotContain` for collections, is no gap to work around or ask for, and a condition that's trivial
   to write needs no custom assertion method.
3. **Never compute a bool and assert on it.** `words.Contains("は雨だ").Must().BeFalse()` or
   `(known <= built).Must().BeTrue()` fails with "was True", and nothing about the words or the counts. `BeTrue` and
   `BeFalse` are for a bool that is itself what the specification is about, such as the result of an `==` operator
   under specification.

**Pick a subject that serializes as data:** names, values, records, lists of them. A failing assertion serializes its
subject into the message, and an object graph that reaches services, such as a domain object holding the services it
uses, or a view model, has crashed the whole test process (Compze.Must, 2026-11-12). Assert on what describes such an
object instead, such as its tags, its parsed words or its id. For several objects, an anonymous object names each part
in the message: `new { Home = TagsOf(home), School = TagsOf(school) }.Must(...)`.

A custom assertion (`RunAssertion`) earns its place when it names a domain concept many specifications check, and its
sname says more than the predicate would.

### Exception assertions
Import `using static Compze.Must.MustActions;` then:
```csharp
Invoking(() => action()).Must().Throw<SomeException>();
await InvokingAsync(async () => await asyncAction()).Must().ThrowAsync<SomeException>();
```
Chain into caught exceptions with `.Which`:
```csharp
Invoking(() => ...).Must().Throw<Exception>().Which.Message.Must().Contain("text");
```


## Attribute Placement

Attribute on the same line as the method:
```csharp
[XF] public void passed_through_is_0() => _fixture.Gate.Passed.Must().Be(0);
```

## Setup & Teardown

- Set up state in the **constructor** — not in a `[SetUp]` or separate method. In specifications, each nesting level's constructor adds its own context.
- Async setup is the exception: tests that need it (e.g. `await Host.StartAsync()`) use the async lifecycle override the base class provides (`InitializeAsyncInternal()` in Compze's `UniversalTestBase`, or xUnit's `IAsyncLifetime`) — constructors cannot await.

## Async Specifications

- Return `Task` or `async Task`.
- **No `.ConfigureAwait(false)` / `.caf()` in specification code** — this is suppressed for specifications.
- Use `InvokingAsync()` for async exception assertions.

## Specification Data

- Inline construction with `new`.
- Numeric ranges: `1.Through(9).Select(...)`.
- `TheoryData<>` for parameterized specifications.

## Access Modifiers & Formatting

- Specification classes and methods: `public` (xUnit requirement).
