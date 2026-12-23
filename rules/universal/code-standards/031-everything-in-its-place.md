# Everything in its proper place

Every interface, class, method, property, etc. should represent a clear abstraction that stays at a consistent level of abstraction, even in its implementation.
Move anything that does not meet this criterion somewhere else.
If there is nowhere to move it, identify the missing abstraction and create it.

## Abstractions refer to logical parts of domains relevant to our application

These are NOT examples of a valid abstraction:
* All methods: doing DLL imports, making database calls, making network calls.
No class is cohesive if it contains logic belonging to many different abstractions that only share such technical details.

These abstractions are the application's domain model (DDD). Each is one concept with one term — its
[ubiquitous language](007-ubiquitous-language.md) word — used identically wherever it appears, in code and prose alike.

## Interfaces and classes
Each member, regardless of accessibility modifier, should clearly be part of the responsibility of this abstraction.

## Method bodies read like clear process descriptions
Ideally, a method body should read similarly to how you would describe what it does to someone in a few words.

If you would describe it as: DoA, DoB, DoC, then an optimal method would probably be three lines that can easily be understood as DoA, DoB, DoC. If you instead see multiple lines implementing DoA, DoB, DoC, they should probably be extracted into their own methods, properties, classes, etc.

Any line that needs an explanatory comment should be refactored,
likely by extracting another method, quite possibly to another class that might need to be created first.

If this new method makes no sense outside of the current method, make it a local method.

## Boolean conditions
Most boolean conditions testing more than a single value should be either properties or methods.
If this makes no sense outside of the current method, make it a local method.

## Local methods
Place local methods last in the method declaring them.

## File per type
As a general rule, create one file for each non-nested type, so that types are easy to browse and find in the file system.
For large nested types, use partial types and OuterType.NestedType.cs as the file names.

**Except a taggregate's tevent declarations:** the whole nested model of a taggregate's tevent interfaces goes in one file,
and their classes in one file beside it. What can happen to a taggregate is read in one place: "Having the full nested
model of what can happen to a taggregate in a single file is hugely helpful to me when reading code" (the user).

## Small cohesive namespaces
Split a namespace into multiple namespaces whenever you can find clear categories/groups of types in it.

Strongly consider splitting it if it contains more files than fit in a human's limited short-term memory. More than 10 is a very strong signal. There is probably some conceptual line between the types. Find it and split the namespace.

Don't force it. If there truly are no reasonably clear separate categories, accept it.

## Reuse is not the goal
The goal is maintainable, easy-to-read code, not DRY. Split as soon as splitting furthers that goal.
This applies to every category above.
