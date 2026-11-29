# The code standards apply at every level, from repository to member

The principles of these standards hold for the whole tree any piece of code lives in, not only for types and members.

- repository, with its own development and release cadence
  - solution
    - solution folder
      - project
        - namespace
          - type
            - member

(Splitting a solution may indicate that splitting the repository should be considered.)

The whole of that tree is considered in the same light when coding. Each level is one SOLID concept, with a name that
tells the truth, holding only what belongs to that concept. Before adding to a project, ask whether it belongs to that
project's concept, as you would before adding a member to a type. If a concept doesn't clearly belong at any level of
the tree, that branch splits: into the missing project, solution folder, solution or repository, as into the missing
class.

Several solutions in one repository can mark something that could, in principle, live in a repository of its own. Or
they can be a deliberate way to work as a mono-repo within one repository, which may be fine.
