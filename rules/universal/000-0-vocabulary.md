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
    - **ainstruction**: Any permanent instruction provided to guide an aagent behavior
    - **uairule**: An instruction given to an agent on startup
    - **pairule**: instruction given to an agent when touching a file matching a path glob
    - **aiskill**: an agent skill as generally understood
  - Misc
    - **harness**: the program, Claude Code or Codex.
    - **hprocess**: the process running an hsession
    - **hsession**: one conversation as the harness keeps it, under the harness's own id: Claude Code's session, Codex's
      thread. A resume or a compaction keeps it; a /clear or a fork starts a new one.
    - **aagent**: a member of the organisation: an LLM a harness runs in hsessions, can communicate with aagents and the user
      - **ragent**: a standing aagent with permanent ainstructions and its own memory outliving hsessions.
      - **hagent**: a one task aagent, started by a ragent or user, dies with the hsession
    - **subagent**: standard term



## banned terms, use of the disambiguated term is required:
  - name
  - project