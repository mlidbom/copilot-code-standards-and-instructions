# Vocabulary: the terms we use, and the words we don't

Our ubiquitous language for talking about development: each term below means exactly one thing. Use them in
ainstructions, documents, comments, commit messages and with Magnus, and the banned words never. Identifiers in code are
not covered.

- basic software terms
  - **sname**: simple/unqualified name
  - **qname**: an sname qualified by one level of naming above it: `Namespace.Type` for types, `Type.InnerType` for
    nested types, `Type.Member` for members, `ParentNamespace.Namespace` for namespaces, Folder/filename.extension for files.
  - **fname**: a fully qualified path:  namespace.type.member, the absolute path to a file.
  - **sproj**: a source code level project of unspecified type 
  - **csproj**: a C# sproj
  - **fproj**: full project: with its own repository capable of an independent release cadence and separate dev organization
  - **cfproj**: candidate fproj: could potentially be a fproj but lives in another fproj currently
- software design
  - **surface**: whatever shows a domain model to a human or a saigent, or lets them act on it, such as a UI, a command
    line, an API, a tool's description or a log
  - **port**: the interfaces an application defines at its boundary, which every adapter of it implements together
    - **driven port**: what the application needs from outside, such as `AgentHarnesses`
    - **driving port**: what the application offers, such as a tapi
  - **adapter**: an implementation of a port; a double is one too
  - **ACL**: anticorruption layer: the sprojs that hide a dependency whose API is no good for our code, which then
    never uses it directly
  - **bux**: an sproj of beautifying, simplifying extensions for another library, used beside it; marked BX
  - **tux**: testing extensions for another library, used by specifications beside it, in an sproj or namespace that
    mirrors the library's namespaces; marked TX, as `CompzeTX.TessagingTX.TypermediaTX.RemotableTypermediaNavigatorTX`
- specifications
  - **specification**: the code that checks an implementation against what it promises
  - **fact**: one check of one aspect of an implementation, within a specification
- tessaging and typermedia, whose other t-words Compze's documentation defines
  - **tapi**: the tessaging and typermedia API of one subsystem or domain, as types: the tommands and tueries it
    answers, the tevents others can subscribe to, and the values they carry. `Tapi` in snames
- AI
  - Configuration
    - **ainstruction**: Any permanent instruction provided to guide a saigent's behavior
    - **airule**: An instruction given to a saigent automatically
    - **sairule**: A airule given on startup
    - **pairule**: an airule given when an saigent touches a file matching a path glob
    - **aiskill**: an saigent skill as generally understood
  - Misc
    - **harness**: the program that runs hsessions, Claude Code, Codex etc.
    - **hprocess**: the process running an hsession
    - **hsession**: Claude Code's session, Codex's thread etc
    - **saigent**: the standard meaning of agent: any LLM that a harness runs
    - **psaigent**: a persistent saigent with an id that its starter gives it, which stays the same through its clears and resumes
    - **aigent**: a psaigent member of the organisation, started by Cloyt: can communicate with aigents and the user.
      A saigent started any other way, such as a `claude` typed in a terminal, is never an aigent, and Cloyt records
      nothing of it.
      - **raigent**: a standing aigent with permanent ainstructions and its own memory outliving hsessions.
        - **head**: a raigent that leads a department and reports to Magnus
      - **haigent**: a one task aigent, started by a raigent or user
    - **user**: the human who uses Cloyt. No aigent is a user, though a harness calls whatever feeds it "user"
    - **delegator**: the aigent that gave another aigent its work: it briefed it, and it gets its report
    - **subagent**: standard term
    - **pow**: a piece of work: what an aigent is assigned to do in an fproj, with its worktrees and branches. Write
      pow or piece of work, never piece alone



## banned terms, use of the disambiguated term is required:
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