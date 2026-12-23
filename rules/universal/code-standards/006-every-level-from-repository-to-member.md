# The code standards apply at every level, from repository to member

The principles of these standards apply to the whole tree that contains any piece of code, not only to types and members.

- repository, with its own development and release cadence
  - solution
    - solution folder
      - csproj
        - namespace
          - type
            - member

Consider the whole tree in a similar way when coding. Each level should be one SOLID concept that contains what belongs to that concept. If a concept doesn't clearly belong at any level of the tree, split that branch into the missing class, namespace, csproj, solution folder, solution or repository.

Types and assemblies are vital encapsulation boundaries. They should form SOLID, well-encapsulated abstractions. Splitting without concern for encapsulation and cohesion can be as bad as putting everything into one csproj or one type.
