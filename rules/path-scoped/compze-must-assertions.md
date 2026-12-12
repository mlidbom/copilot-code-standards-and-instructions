Use the custom **`Must`** assertion library — not xUnit `Assert` or FluentAssertions:

Must always provides the code of the assertion as part of the failure message and thus makes most custom assertion methods unnecessary.
For most usages the `Must` method itself is perfectly sufficient
 
```csharp
words.Must(it => !it.Contains("は雨だ")); // In the failure message: "words.Must(it => !it.Contains("は雨だ"));"  
value.Must().Be(expected);
value.Must().NotBeNull();
collection.Must().HaveCount(5);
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
3. **Never compute a bool and assert on it.** `words.Contains("は雨だ").Must().BeFalse()`. Doing so means the failures messages will just contain false/true instead of the full serialized value of `words` as they would have if you used `words.Must(it => !it.Contains("は雨だ"))` 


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