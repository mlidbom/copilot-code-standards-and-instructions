# Vocabulary: the terms we use, and the words we don't

Our ubiquitous language for talking about development: each term below means exactly one thing. Use them in
ainstructions, documents, comments, commit messages and with Magnus. Never use the banned words. Identifiers in code are
not covered.

- basic software terms
  - **sname**: simple/unqualified name
  - **qname**: an sname qualified by one level of naming above it: `Namespace.Type` for types, `Type.Member` for members, `ParentNamespace.Namespace` for namespaces, Folder/filename.extension for files. The qname of a nested type includes every level of its nesting: `RootType.InnerType.LeafType`.
  - **fname**: a fully qualified path: namespace.type.member, or the absolute path to a file.
  - **sproj**: a source-code-level project of unspecified type
  - **csproj**: a C# sproj
  - **fproj**: full project: has its own repository, capable of an independent release cadence and separate development organization
  - **cfproj**: candidate fproj: could be an fproj but is currently in another fproj
- software design
  - **surface**: whatever shows a domain model to a human or a saigent, or lets them act on it, such as a UI, a command
    line, an API, a tool's description or a log
  - **port**: the interfaces an application defines at its boundary, which every adapter of it implements together
    - **driven port**: what the application needs from outside, such as `AgentHarnesses`
    - **driving port**: what the application offers, such as a tapi
  - **adapter**: an implementation of a port; a double is also an adapter
  - **ACL**: anticorruption layer: the sprojs that hide a dependency whose API is unsuitable for our code, which then
    never uses it directly
  - **bux**: an sproj of beautifying, simplifying extensions for another library, used beside it; marked BX
  - **tux**: testing extensions for another library, used by specifications beside it, in an sproj or namespace that
    mirrors the library's namespaces; marked TX, as in `CompzeTX.TessagingTX.TypermediaTX.RemotableTypermediaNavigatorTX`
- specifications
  - **specification**: the code that checks an implementation against what it promises
  - **fact**: one check of one aspect of an implementation, within a specification
- tessaging and typermedia; Compze's documentation defines their other t-words
  - **tapi**: the tessaging (typermedia and tessagebus) API of one subsystem or domain, as types: the tommands, tueries and tevents exposed.
- AI
  - Configuration
    - **ainstruction**: Any permanent instruction provided to guide a saigent's behavior
    - **airule**: An instruction given to a saigent automatically
    - **sairule**: An airule given on startup
    - **pairule**: an airule given when a saigent touches a file matching a path glob
    - **aiskill**: a saigent skill as generally understood
  - Misc
    - **harness**: the program that runs hsessions, such as Claude Code or Codex
    - **hprocess**: the process running an hsession
    - **hsession**: Claude Code's session, Codex's thread, etc.
    - **saigent**: the standard meaning of agent: any LLM that a harness runs
    - **psaigent**: a persistent saigent whose starter gives it an id that stays the same through its clears and resumes
    - **aigent**: a psaigent member of the organisation, started by Cloyt: can communicate with aigents and the user.
      A saigent started any other way, such as by typing `claude` in a terminal, is never an aigent, and Cloyt records
      nothing about it.
      - **raigent**: a standing aigent with permanent ainstructions and its own memory that outlives hsessions.
        - **head**: a raigent that leads a department and reports to Magnus
      - **haigent**: a one-task aigent, started by a raigent or user
    - **user**: the human who uses Cloyt. No aigent is a user, although a harness calls whatever feeds it "user"
    - **delegator**: the aigent that gave another aigent its work: it briefed that aigent and receives its report
    - **subagent**: standard term
    - **pow**: a piece of work: what an aigent is assigned to do in an fproj, with its worktrees and branches. Write
      pow or piece of work, never piece alone



## banned terms: use the disambiguated term instead
  - name: when talking about anything that has a symbol anywhere in code
  - project: whenever talking about our csproj files or repositories/projects
  - contract: when a port, a specification or an interface's types say it
  - claim: when meaning a fact or an assertion
  - when talking about AI
    - agent
    - session
    - helper
    - user: when meaning a delegator, or whoever put a prompt into an input box
    - piece: when meaning a pow
