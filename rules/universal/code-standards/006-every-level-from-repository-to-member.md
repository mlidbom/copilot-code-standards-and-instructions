# The code standards apply at every level, from repository to member

The principles of these standards hold for the whole tree any piece of code lives in, not only for types and members.

- repository, with its own development and release cadence
  - solution
    - solution folder
      - sproj
        - namespace
          - type
            - member

(Splitting a solution may indicate that splitting the repository should be considered.)

The whole of that tree is considered in the same light when coding. Each level is one SOLID concept, with a name that
tells the truth, holding what belongs to that concept. If a concept doesn't clearly belong at any level of
the tree, that branch splits: into the missing class, namespace, csproj, solution folder, solution or repository.

Types and assemblies are vital encapsulation boundaries. They should form SOLID well encapsulated abstractions. Splitting without concern for encapsulation and cohesion can be as bad as cramming everything into one csproj or one type.  
 
