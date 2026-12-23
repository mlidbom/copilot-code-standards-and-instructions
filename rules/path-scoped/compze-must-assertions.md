Use the custom **`Must`** assertion library, not xUnit `Assert` or FluentAssertions:

Must always includes the code of the assertion in the failure message, which makes most custom assertion methods unnecessary.
For most uses, the `Must` method itself is sufficient.
 
```csharp
words.Must(it => !it.Contains("は雨だ")); // In the failure message: "words.Must(it => !it.Contains("は雨だ"));"  
value.Must().Be(expected);
value.Must().NotBeNull();
collection.Must().HaveCount(5);
```

A failing assertion's message shows its own source text and the serialized state of the value it asserts on, so **the
subject you pick and the assertion you write are the failure message.** In order of preference:

1. **A built-in assertion that fits:** `Be`, `DeepEqual`, `SequenceEqual`, `Contain`, `HaveCount`, `BeGreaterThan`
   and the rest. Each exists because its message is better for its case, such as `Be`'s diff.
2. **Otherwise a one-line predicate, on the value whose state explains a failure.**
   When `words.Must(it => !it.Contains("は雨だ"))` fails, it shows the predicate and every word. In the middle of a chain, the same
   check is `Satisfy`; before Compze.Must 0.18.0-alpha, only `Satisfy` performs it. Therefore, a missing
   built-in, such as `NotContain` for collections, is not a gap to work around or ask for, and a condition that is trivial
   to write needs no custom assertion method.
3. **Never compute a bool and assert on it**, as in `words.Contains("は雨だ").Must().BeFalse()`. The failure message then contains only false/true instead of the full serialized value of `words`, as it would with `words.Must(it => !it.Contains("は雨だ"))`.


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
