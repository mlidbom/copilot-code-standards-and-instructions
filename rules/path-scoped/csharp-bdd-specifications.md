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
Many existing specifications don't yet follow this style, but most new specifications should.

## Prefe Black-box (integration) specifications, not unit tests
Specifications should verify that things **actually work correctly together**. They are **not** unit tests
- No mocking frameworks — use real implementations or custom test doubles for components that cannot be made to work well with tests.
- No direct constructor calls to domain services — resolve services through the container.
- Specifications share most of the production DI wiring, differing only in the wiring of the test doubles that tests may use instead of production components that an intractable to run in the test (hard/impossible to isolate and run in parallel, hard/impossible to get to run sufficiently fast for quick development iteration).
- Use or create base classes that handle setup/teardown and provide helper methods for resolving services, creating test data, and other common tasks. This keeps the specifications focused on the behavior being specified, not on the mechanics of setting up tests.

- **Resolve components from the DI container reusing most of the production wiring**
- **Don't make constructors, fields, or methods public just so tests can access them.**


### The structure of a specification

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

Example: `Specifications.Contracts.AssertionMethods.NotNull` is all namespace/folder (categorization), then `ThrowsWhenCalledWith` is a class, and `null_string` is the fact.


### Naming accuracy

The fnames are the specification — they must precisely match reality:

- **Class snames must describe the actual setup**, not an idealized or generalized version. If the constructor registers with an email missing the `@` sign, say `that_is_missing_the_at_sign`, not `with_bad_format`. If it sets up both an invalid email and a weak password, don't call it `verifying_validation` — call it `with_invalid_email_and_weak_password`.
- **Specification method snames must describe what is actually asserted.** If the assertion checks that both email and password errors are returned, don't name it `email_error_is_returned` — name it `email_and_password_validation_failures_are_returned`.

## Framework & Base Class

## Specification Attributes

| Attribute | Purpose |
| --- | --- |
| `[XF]` | **Exclusive Fact — the default for new specifications.** Only runs in the declaring class (not inherited), enabling BDD-style nested inheritance. |
| `[Fact]` in an abstract base class | For facts every derived class must run, such as a contract each implementation is held to: each derived class runs them, where an `[XF]` there would run in none. |


## Setup & Teardown

- Set up state in the **constructor** — not in a `[SetUp]` or separate method. In specifications, each nesting level's constructor adds its own context.
- Async setup is the exception: tests that need it (e.g. `await Host.StartAsync()`) use the async lifecycle override the base class provides (`InitializeAsyncInternal()` in Compze's `UniversalTestBase`, or xUnit's `IAsyncLifetime`).

## Async Specifications

- Return `Task` or `async Task`.
- Use `InvokingAsync()` for async exception assertions.