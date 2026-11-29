# Vocabulary: the terms we use, and the words we don't

Our ubiquitous language for talking about development: each term below means exactly one thing. Use them in
ainstructions, documents, comments, commit messages and with Magnus, and the banned words never. Identifiers in code are
not covered.

- basic software terms
  - **sname**: simple/unqualified name
  - **fname**: a fully qualified path:  namespace.type.member
  - **sproj**: a source code level project: csproj 
  - **fproj**: full project: with its own repository capable of an independent release cadence and separate dev organization
  - **cfproj**: candidate fproj: could potentially be a fproj but lives in another fproj currently
- AI
  - Configuration
    - **ainstruction**: Any permanent instruction provided to guide an aigent behavior
    - **sairule**: An instruction given to an agent on startup
    - **pairule**: instruction given to an agent when touching a file matching a path glob
    - **aiskill**: an agent skill as generally understood
  - Misc
    - **harness**: the program that runs hsessions, Claude Code, Codex etc.
    - **hprocess**: the process running an hsession
    - **hsession**: Claude Code's session, Codex's thread etc
    - **aigent**: a member of the organisation: an LLM a harness runs in hsessions, can communicate with aigents and the user
      - **raigent**: a standing aigent with permanent ainstructions and its own memory outliving hsessions.
      - **haigent**: a one task aigent, started by a raigent or user, dies with the hsession
    - **subagent**: standard term



## banned terms, use of the disambiguated term is required:
  - name
  - project