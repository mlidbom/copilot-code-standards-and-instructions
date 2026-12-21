---
name: standard-snames-and-terms
description: >-
  The shapes and the standard technical terms our code and texts use, as before-and-after pairs from our own code.
  Read it before choosing a sname for a new type or a public member, before renaming one, and when a doc comment, a
  message or a document needs a word for what code does.
---

# Standard snames and terms

Name each thing as most .NET code names such a thing, in the field's standard terms. A sname that is already conventional
stays as it is. Every pair below is from Compze or Cloyt: the "before" was in the code, and the user chose or approved the
"after".

## Shapes

**A type is a noun, with its modifiers first.**

| Before | After |
|---|---|
| `HProcesses.IWhatRunsAgentHarnesses` | `IAgentHarnessRunner` |
| `HSessions.HowAnHSessionBegan` | `HSessionOrigin` |
| `EndpointProcessLock.ALookForAnAsk` | `HandoverRequestPollResult` |
| `InTheApi.HandlersOfTheTopicResource` | `TopicResourceHandlers` |
| `Waiting.MessagesWaitingForAnAigent` | `AigentMessageQueue` |
| `Peers.IPeerMemory`, `Peers.RememberedPeer` | `IKnownPeers`, `KnownPeer` |
| `Outbox.Forgetting`, the worker that deletes received tessages | `Outbox.Cleanup` |
| `Typermedia.EndpointSpeaksAnotherProtocolVersionException` | `ProtocolVersionMismatchException` |
| `Testing.IEndpointThatFailsItsConnections` | `IConnectionFailingEndpoint` |
| `Administration.IAdministrationTeventsMayHaveBeenMissed` | `IAdministrationTeventsDropped` |
| `HandlerRegistration.TessageHandlerRoster` | `TessageHandlerMap` |
| `RemoteCallLifetime.HowItsTokenIsCancelled.OnAThreadOfItsOwn` | `TokenCancellationMode.DedicatedThread` |
| `Exceptions.EndpointNotReadyWithinPatienceException` | `EndpointNotReadyException` |
| `McpServer.SurroundingsOfTheTopicsServer` | `TopicsServerDependencies` |
| `StageOfAnAigentStart`, `OutcomeOfAnAigentStart` | `AigentStartStage`, `AigentStartOutcome` |
| `MemoryImageStateStore.TaggregateOfAFile`, the class and id of the taggregate a file holds | `TaggregateFileIdentity` |
| `MemoryImageStateStore.ChangesFoundInStorage` | `StorageChanges` |
| `Testing.IFileSystemInMemory` | `IInMemoryFileSystem` |
| `Shared.SharedTomponentSlotInAnOwner`, a slot paired with one owner | `BoundSharedTomponentSlot` |
| `Tevents.IGetSetTaggregateEntityTeventEntityId`, `Tevents.IGetTaggregateEntityTeventEntityId` | `ITeventEntityIdGetterSetter`, `ITeventEntityIdGetter` |
| `TessageTypes.ICreateMyOwnResultTuery`, a tuery that creates its result where it is, with no call to an endpoint | `IResultCreatingTuery` |
| `SystemBX.IFailuresReportedOncePerRun`, which reports a run of the same failure once | `IDeduplicatingFailureReporter` |
| `ProcessLocks.AskingTake`, how a take that requested a handover ended | `HandoverTakeOutcome` |
| `Tasks.TaskAwaitableResumingOnTheThreadPool`, `Tasks.AsyncEnumerableResumingOnTheThreadPool<T>` | `ThreadPoolResumingTaskAwaitable`, `ThreadPoolResumingAsyncEnumerable<T>`, as .NET's `ConfiguredTaskAwaitable` |
| `Exceptions.TakeLockTimeoutException`, `Exceptions.AwaitingConditionTimeoutException` | `LockTimeoutException`, `ConditionWaitTimeoutException` |
| `xUnitBDD.ScenarioOfTheClass`, the fixture that holds the scenario a class's facts share | `SharedScenario` |

**A method is a verb.** A query may be a noun.

| Before | After |
|---|---|
| `EndpointProcessLock.LookAsync` | `PollForHandoverRequestAsync` |
| `ExactlyOnceEndpointBuilder.KeepTheTommandRunnerLocksIn` | `StoreTommandRunnerLocksIn` |
| `TestingEndpointHost.AwaitEndpointsAtRestAsync` | `AwaitNoTessagesInFlightAsync` |
| `TestingEndpointHost.AwaitEndpointsHaveMetEachOtherAsync` | `AwaitEndpointsHaveDiscoveredEachOtherAsync` |
| `HandledIn`, `AnsweredFrom`, for what carries out a tommand or a tuery | `Execute` |
| `WhyItCannotBeATag` | `GetValidationError` |
| `ITommandHandlingAttempt.RecordAtOnce(record)` | `CommitRecord(record)` |
| `IRetryPolicy<TTommand>.AfterFailure(tommand, failedAttempt)`, which returns the decision | `Decide(tommand, failedAttempt)` |
| `TestingEndpointHost.AwaitFatalStopOfAsync(endpoint)` | `AwaitFatalStopAsync(endpoint)` |
| `ITaggregateTables.RunHoldingTheTablesAsync(purpose, waitingAtMost, batch)` | `RunWithTablesLockedAsync(purpose, timeout, batch)` |
| `ITaggregateJsonFiles.TaggregateFromFileText(taggregateClass, text)` | `DeserializeTaggregate(taggregateClass, text)` |
| `SharedTomponentSlot.In(owner)`, which pairs the slot with an owner | `BindTo(owner)` |
| `ITaggregateReferenceCE.StillPresent()`, on a sequence of references | `SelectExisting()`, a sequence operator as LINQ's `Select` |
| `PublisherTeventCE.Tevents()`, on a sequence of wrappers | `SelectTevents()` |
| `PublisherTevent.WrapperTypeMatchingAllWrappingsOf(teventType)`, which returns `IPublisherTevent<>` closed over the tevent type | `GetWrapperInterfaceType(teventType)` |
| `IFailuresReportedOncePerRun.ARoundSucceeded()`, `Forget(thing)` | `ReportSuccess()`, `Reset(key)` |
| `IAsyncLock.SetTimeToWaitForStackTrace(timeToWaitForStackTrace)` | `SetStackTraceFetchTimeout(timeout)` |
| `TeventStoreRegistrar.TeventStoreForFlexibleTesting(migrations, declare)`, the one registration that takes migrations | `TeventStoreWithMigrations(getMigrations, declare)` |
| `IDatabaseProcessLocks.TryTakeAskingItsHolderAsync`, which requests the holder to release the lock | `TryTakeWithHandoverAsync` |
| `SessionScopedLock<T>.Holding(work)`, `IDatabaseProcessLocks.TryRunHoldingAsync(…, whileHeld, …)` | `RunWithLockHeld(work)`, `TryRunWithLockHeldAsync(…, work, …)` |
| `IPoolableConnection.ThrowAwayItsSession()` | `DiscardSession()` |
| `IPgSqlConnectionPool.APoolOfItsOwn(…)`, `ASessionScopedLock(…)`, instance methods that create | `CreateDedicatedPool(…)`, `CreateSessionScopedLock(…)` |
| `IProcessLockFamily.LockNamed(lockName)`, an instance method that creates | `CreateLock(lockName)`: in a lock library "get the lock" reads as acquiring it |
| `IStoredJson.WhatTheRewriteLost(type, stored, rewritten)`, which returns a line of text for each loss | `DescribeLosses(type, stored, rewritten)` |
| `IUnitOfWorkResolver.InTheAmbientTransaction(scopeResolver)`, which pairs the scope with the ambient transaction | `JoinAmbientTransaction(scopeResolver)` |
| `UnitOfWorkId.TryReportAfterCommit(failure)` | `TryReportPostCommitFailure(failure)` |
| `IReservedDatabase.SharedWithAnotherProcess()`, which gives the reservation for another process to join | `ShareReservation()` |
| `ISharesOneScenario.Once(action)`, `Once(built)` | `RunOnce(action)`, `BuildOnce(build)` |
| `AssertionPrimitive.RunAssertionThatANullValueFails(…)` | `RunAssertionRequiringValue(…)` |

**A method that says yes or no is `Is…`, `Has…` or `Can…`.**

| Before | After |
|---|---|
| `ITypeMap.KeepsTheNameOf(type)` | `IsStableNamed(type)` |
| `IMutableTeventDispatcher.Handles(tevent)`, `SelfGeneratingQueryModel.HandlesTevent(tevent)` | `CanHandle(tevent)`, `CanApplyTevent(tevent)` |
| `TestEnv.PerformanceTestsAssertTheirTimings`, a property | `PerformanceTimingAssertionsEnabled` |
| `StoredMember.HoldsAValue`, a property | `HasValue` |
| `AssemblyTypeMapperAttribute.MapsEveryTypeThatCanBeAValue`, a property an assembly sets | `IsExhaustive`, C#'s word for covering every case |

**A method that returns something is `Get…`, or `Find…` when it may find nothing.**

| Before | After |
|---|---|
| `InterprocessEndpointRegistry.AddressOfAsync` | `GetAddressAsync` |
| `ITaggregateJsonFiles.PathOf` | `GetPath` |
| `ITaggregateJsonFiles.TaggregateWhoseFileIs` | `FindTaggregate` |
| `ITaggregateStoreBulkReader.ReferencesToAll` | `GetAllReferences` |
| `ITaggregateJsonFiles.FileTextOf(taggregate)` | `GetFileText(taggregate)` |
| `ITaggregateStoreReader.Reference<TTaggregate>(id)` | `GetReference<TTaggregate>(id)` |
| `SnapshotRoundTrip.DifferencesBetweenItAndItsCopy(taggregate, createEmpty)` | `FindDifferences(taggregate, createEmpty)` |
| `IDatabaseProcessLocks.HolderOf(lockName)`, which reads the record of who last took the lock | `FindRecordedHolder(lockName)` |
| `IDatabaseProcessLocks.WhoAsksForAsync(lockName)`, `TheirDatabase()` | `FindHandoverRequesterAsync(lockName)`, `GetDatabaseDescription()` |
| `PooledDomainDatabase.NumberOfAnEndpointJoining(endpointId)`, whose first call assigns the number | `GetOrAssignEndpointNumber(endpointId)`: a plain `Get…` would hide the assignment |
| `IStoredJson.MembersIn(type, json)`, `SerializedDataVersions.VersionOf(assembly)` | `GetStoredMembers(type, json)`, `GetVersion(assembly)` |
| `IUnitOfWorkResolver.ThatBegan(transaction)`, null for a transaction no runner began | `FindManaging(transaction)` |
| `ITypeIdInterner.InternedIdsOf(typeId)`, `LoadedInternedIdsOf(typeId)` | `GetInternedIds(typeId)`, `GetLoadedInternedIds(typeId)` |
| `IInternerWriteSession.CurrentNameOf(typeId)`, null when there is no such type | `FindCurrentName(typeId)` |
| `IProcessLock.LastHoldersDescription()`, null when no holder has written one | `FindLastHolderDescription()` |
| `IDbPool.DatabaseFor(reservationName)`, which gives a handle and reserves nothing itself | `GetDatabase(reservationName)`, as `IMongoClient.GetDatabase` |

**A tapi's types say their kind, and a tuery or tommand begins with its verb.** `Get…Tuery` returns one thing,
`List…Tuery` several. The user, of `AccountTuery` beside `GetAccountDetailsTuery`, `GetAccountSummaryTuery` and
`ListAccountSummariesTuery`: "Which of these do I assume when I see just AccountTuery?"

| Before | After |
|---|---|
| `Documentation.AccountTuery` | `GetAccountTuery` |
| `Documentation.RunningEditorsTuery` | `ListRunningEditorsTuery`, which returns a `RunningEditorsResource` |
| `Documentation.RegisterAccount`, `Administration.RetryFailedTessage` | `RegisterAccountTommand`, `RetryFailedTessageTommand` |
| `DocumentDbApi.TueryApi.TryGetDocument` | `TryGetDocumentTuery` |
| `Administration.FailedTessage` | `FailedTessageResource` |
| `Administration.FailedTessagesPage` | kept: a page is an alternative to a resource, not something to add `Resource` to |
| `TeventStoreApi.TueryApi.TaggregateLink`, which gets a taggregate for update | `GetTaggregateForUpdateTuery`: a query against a store, not a link |
| `Tueries.TaggregateLink`, `Tueries.EntityLink`, `Tueries.NewableResultLink` | kept: a link is a tuery that leads to one specific resource |

**A builder's option is an imperative verb,** as .NET's builders have: `UseSqlServer`, `AddLogging`.

| Before | After |
|---|---|
| `ExactlyOnceEndpointBuilder.HandsOverBetweenProcesses` | `EnableProcessHandover` |
| `MemoryImageStateStoreBuilder.StoredInJsonFiles` | `StoreInJsonFiles` |
| `MemoryImageStateStoreBuilder.LoadingOnThreads` | `LoadOnThreads` |
| `TaggregateFilesBuilder.AcceptingNonAtomicCommitsWithADatabase` | `AllowNonAtomicCommitsWithDatabase` |
| `EndpointBuilder.TransportProtocol(registerProtocol)`, a bare noun | `ConfigureTransport(registerTransport)` |
| `ExactlyOnceEndpointBuilder.RetryPolicy(policy)` | `UseRetryPolicy(policy)` |
| `EndpointBuilder.HandlerAvailabilityTimeout(timeout)` | `SetHandlerAvailabilityTimeout(timeout)` |
| `MemoryImageStateStoreBuilder.WaitingForAnotherMemoryImageToReleaseTheStorage(atMost)` | `WaitForStorageRelease(timeout)` |
| `TaggregateFilesBuilder.FolderOf<TTaggregate>(name)` | `UseFolder<TTaggregate>(name)` |
| `TaggregateFilesBuilder.StartingFromAMemoryPackCache()` | `UseMemoryPackCache()` |
| `TaggregateFilesBuilderTestingCE.OnAFileSystemInMemory()` | `UseInMemoryFileSystem()` |

**A callback is registered with `On…`.**

| Before | After |
|---|---|
| `ExactlyOnceEndpointBuilder.WhenClaimed` | `OnClaimed` |
| `ExactlyOnceEndpointBuilder.WhenAskedToHandOver` | `OnHandoverRequested` |

**No article and no possessive in a sname:** a, an, the, its, their. Where dropping it leaves a clause, the sname is
rebuilt as a noun or a verb.

| Before | After |
|---|---|
| `IEndpoint.HandOverToASuccessorAsync` | `HandOverToSuccessorAsync` |
| `MemoryImageStateStoreBuilder.StoredInTheDomainDatabase` | `StoreInDomainDatabase` |
| `IFileSystemInMemory.RestartTheMachine` | `RestartMachine` |
| `TestingEndpointHost.EnvironmentWithoutItsEndpointRegistry` | `EnvironmentWithoutEndpointRegistry` |
| `TestDatabaseSchemas.SetUpByThePool`, `CreatedByTheirUsers`, an enum's two values | `CreatedByPool`, `CreatedByUsers` |

**A property, a field or a parameter is a noun.**

| Before | After |
|---|---|
| `EndpointBuilder.HandlerAvailabilityPatience(patience)` | `HandlerAvailabilityTimeout(timeout)` |
| `FailedTessage.FailedTries` | `FailedHandlingAttempts` |
| `EnableProcessHandover(WaitTimeout waitingAtMost)` | `EnableProcessHandover(WaitTimeout timeout)` |
| `HandOverToSuccessorAsync(TimeSpan successorAnnouncesWithin)` | `HandOverToSuccessorAsync(TimeSpan successorAnnouncementTimeout)` |
| `ITypeMap.TypesMappedToAGuidOfTheirOwn` | `MappedTypes` |
| `ITypeMap.TypesOfTheAssembliesDeclaredStableNamed` | `StableNamedAssemblyTypes` |
| `FailedTessage.FailingTime`, a `TimeSpan` | `FailingDuration` |
| `TommandExecutionPolicy.CancelHandlingAttemptAfter` | `HandlingAttemptTimeout` |
| `EndpointRegistryServer.ListensAt` | `Address` |
| `EndpointDeclaration.PeersNotQueuedFor` | `UnqueuedPeers` |
| `ProtocolVersionMismatchException.TheEndpointSpeaks`, `ThisProcessSpeaks` | `EndpointProtocolVersion`, `LocalProtocolVersion` |
| `HandlingOrder.AsAdmitted`, `HandlingOrder.None` | `Ordered`, `Unordered` |
| The parameters `asEachClientConnects`, `listenOn`, `orderingPartitionOf` | `onClientConnected`, `listenAddress`, `partitioner` |
| The parameters `folderWith`, `keysOf`, functions that return the folder and the keys | `getFolder`, `getKeys` |
| `LoadOnThreads(int atMost)` | `LoadOnThreads(int maxThreads)` |
| `LoadFromStorage(Action? changeTheStorageFirst)`, an action that runs before the load | `LoadFromStorage(Action? beforeLoad)` |
| `ITaggregateReferenceCE.CurrentIfPresent`, an `Option` | `CurrentOrNone`, as .NET's `FirstOrDefault` |
| `IGetTaggregateEntityTeventEntityId.GetId(tevent)` beside `SetEntityId(tevent, id)` | `GetEntityId(tevent)` |
| `ITypeMapCE.AssembliesOfItsTypes()`, an extension method | `ITypeMap.Assemblies` |
| `TommandExecutionPolicy.MaximumConcurrentTries` | `MaximumConcurrentHandlingAttempts` |
| `Coordinator.Line`, `Coordinator.WorkAwaitingItsTime` | `ReadyQueue`, `DelayedWorkQueue` |
| `ProcessIdentity.OfCurrentProcess` | `ProcessIdentity.Current`, as .NET's `Thread.CurrentThread` |
| `UnitOfWorkId.OfTheAmbientTransaction()` | `UnitOfWorkId.Current`, a property, as .NET's `Transaction.Current` |
| The parameters `maxTries`, `theString`, `theTevent`, `assembliesOfTheStoredClasses` | `maxAttempts`, `singular`, `tevent`, `storedClassAssemblies` |
| The parameters `reportAFailure`, `reportTheRecovery`, `runBeforeHandlers`, callbacks named as clauses | `onFailure`, `onRecovery`, `action` |
| The parameters `onLostWhileHeld`, `takeTheLock`, `releaseTheLock` | `onLockLost`, `takeLock`, `releaseLock` |
| `AskingTake.TimeItAsked`, a `TimeSpan` | `HandoverTakeOutcome.RequestDuration` |
| `ISerializedDataMigration.From`, `To`, the versions a migration reads at and rewrites at | `SourceVersions`, `TargetVersions` |
| `StoredMember.OfItsType`, the text `Namespace.Type.Member` | `FullName` |
| The parameters `isAnAbsenceOfAValue`, `keyOf`, functions | `isNoneType`, `keySelector`, .NET's term |
| `Why` | `Reason` |

## A sname that looks conventional and tells less

The new sname tells someone who has never used the thing at least as much as the old one did. Shorter is no reason.

| Before | First choice, turned down | After |
|---|---|---|
| `Aigents.ChangesSubscribedTo` | `Aigents.Subscriptions` | `Aigents.ChangeSubscriptions` |
| `Ui.GoingBackAndForward` | `Ui.Navigation` | `Ui.HistoryNavigation` |
| `Records.InTheMemoryImage` | `Records.Storage` | `Records.MemoryImageStorage` |
| `Ui.Hub` | `Ui.Client` | `Ui.TapiClient` |
| `src/HostingAnInstallation` | `src/Hosting` | `src/InstallationHosting` |
| `SpecificationRunner.WatchingClasses` | `Monitoring` | `ClassWatching`, since its type is `WatchedSpecificationRun` |
| `aigents what-ending-would-lose` | `aigents preview-end` | `aigents show-end-losses`, after `ClaudeCodeEndLosses` |
| `Cloyt.ClaudesSetupForCodex.csproj` | `Cloyt.CodexSetup.csproj` | kept: its types and its program say `ClaudesSetupForCodex` |
| `rehearse-a-publish-over-the-published-build` | `rehearse-publish-upgrade` | kept. The user: "rehearse what? If you had not told me I would have had no clue whatsoever what those commands where for" |

## Standard terms, in snames, comments, messages and documents

| What happens | The term | Not |
|---|---|---|
| Data is written to a database or a file | store. A store persists its taggregates | keep |
| A lock, a reference or a connection stays in use | hold | keep |
| Something stays the same through a change | retain, preserve | keep |
| One run of something that may fail, and running it again | attempt, retry | try, tries |
| An operation or a value is turned down | reject | refuse |
| A process or a caller wants something done | request | ask |
| A method gives its result | return | answer |
| A peer or a server gives its reply | respond | answer |
| Others learn that something happened | notify, report, announce | tell, hear of |
| A value shows something | indicate, determine | tell |
| Work can't go on until other work has | block | hold up |
| How long a wait may last | timeout | patience |
| An argument is given to a call | pass | hand |
| A resource is given up | release | let go of, give back |
| One process takes over what another ran | handover, the noun. The verb is "hands over" | hand-over |
| Looking at a state again and again | poll | look |
| Messages or work wait their turn | queue, enqueue | line, waiting |
| An endpoint has received another's advertisement | discover | meet |
| A thing comes to exist, and a thing starts to run | create, start | begin, launch |

In a sentence:

| Before | After |
|---|---|
| "The publishing endpoint keeps the schedule in its durable inbox." | "The publishing endpoint stores the schedule in its durable inbox." |
| "Each class the store keeps is mapped to a type identity." | "Each class the store persists is mapped to a type identity." |
| "…is marked failed at its first try, since no try can mend that." | "…is marked failed at its first handling attempt, since no attempt can fix that." |
| "A start refused once it asked says the running process didn't answer." | "A start rejected after its request says the running process didn't respond." |
| "It waits, holding no thread, until every tevent has been observed." | "It waits, without blocking a thread, until every tevent has been observed." |
| "The partitioner answers an `OrderingPartitionId`." | "The partitioner returns an `OrderingPartitionId`." |

## What to avoid

- **A coined word where the field has a term:** "patience" for a timeout, "peer memory" for the known peers, "at rest" for
  no tessages in flight.
- **Two words for one concept:** `AtLeastOnce.ITommandAttempt` beside `FailedTessage.FailedTries`. Both say attempt now.
- **A sname that leaves out what it is about:** `Administration.ITessageTryFailed` became
  `ITessageHandlingAttemptFailed`. The user: "There is no such thing as trying a tessage. There is such a thing as trying
  to handle a tessage."
- **An article, a possessive or a clause in a sname:** `ITypeMap.TypesMappedToAGuidOfTheirOwn`. The user: "OfTheirOwn
  makes my head explode." Of `IStoredJson.WhatTheRewriteLost`: "reading that sure is a What-the-F moment."
- **A sname that needs its doc comment to be understood.**
- **A second word for what the types already say:** "monitoring" beside `WatchedSpecificationRun`, "end previews" beside
  `ClaudeCodeEndLosses`.
- **A suffix made up to get past a collision,** or a namespace named for the kind of its types, such as `…Operations`,
  where the domain has a word.
- **A coined word in prose for something that has a sname:** "pin" for a `JsonPropertyName` attribute. The user: "Please
  stop using the name pin. Use the actual property name. Not some made up term that you came up with."
- **A message that calls an argument something else than its sname:** "A topic needs a title" while the parameter was
  `line`.

## What stays

- **Plain English with no technical term behind it:** "keeps failing", "tries to take the lock", "a tommand tells its one
  handler to do something".
- **A short "For" or "Of" where the compound would mislead:** `QuestionForTheUser`, not `UserQuestion`. The user: "I'm
  not a fan of absolute bans, sometimes it can be clearer."
- **A tevent's nesting,** which reads as a sentence: `IAigentTevent.Running.Began.Resumed`.
- **The tueries of a typermedia resource, which are nouns:** each is a link that a navigator follows, not a call that
  fetches. `EndpointAdministration.FailedTessagesOf`, `FailedTessagesPage.Next`.
  Their types have the verb: `EditorsStartResource.RunningEditors` returns a `ListRunningEditorsTuery`.
- **`ForTevent`, `ForTommand` and `ForTuery` on the registrars,** which read as "register a handler for".
- **A builder's declaration of a thing, named by that thing:** `MemoryImageStateStoreBuilder.Taggregate<TTaggregate>()`
  and `Index(…)`, beside its options, which are verbs.
- **A member named as its .NET counterpart has it:** `IInMemoryFileSystem.ReadAllText`, `WriteAllText` and
  `GetLastWriteTimeUtc`, as `File`'s.
- **A verb that says when it may be called:** `IEntityCollectionManager.AddByPublishing` and `AddWhileRestoring`.
- **A marker interface that states a rule about the type that implements it,** and reads as a sentence with that type as
  its subject: `class RegisterUser : IMustBeSentTransactionally`.
- **A sname whose length is its warning:**
  `TeventStoreTestingExtensions.ListAllTeventsForTestingPurposesAbsolutelyNotUsableForARealTeventStoreOfAnySize`.
- **`When_…` specification classes and their facts,** which are sentences.
- **The words of a vendor's format or protocol:** "connection refused" is TCP's.

## Our conventions

- **Suffixes:** `…Tommand`, `…Tuery`, `…Resource` or `…Page` for what a tapi's tuery returns, `…TestDouble`, `…Snapshot` for a
  taggregate as its store holds it, `…Reader` and `…Updater` for a taggregate's read and write sides.
- **A class of extension members for a type of ours is `{TypeName}MI`, for mixin,** when its members are part of the
  type's main API and it is declared beside the type: `ITaggregateReferenceMI`, `IExactlyOnceTommandHandlerRegistrarMI`.
  The user: "Where MI fits use MI. If it is not some random extension, but part of the main API of the type, I think MI
  is good". Extensions that another package adds to a type are `{TypeName}{Feature}Extensions`:
  `EndpointBuilderTestingExtensions`. `BX` marks a bux and `TX` a tux, and nothing ends in `CE`.
- **A factory method on an interface that creates a new thing is `New`,** as `IMonitor.New()`, `IAsyncLock.New(timeout)` and
  `IThreadGate.NewClosed(timeout)`: the interface hides which class it creates. `IDbPool.MsSql()` became `IDbPool.NewMsSql()`, and
  `IMutex.Global(name)` became `IMutex.NewGlobal(name)`. A value's id is `New()` too: `EntityId.New()`.
- **A factory method that gives what a source holds is `From…`,** on an interface or a class, and `Create` or `Parse`
  elsewhere, not `Of` or `In` alone: `ReadinessTypes.These(types)` became `From(types)`,
  `ReadinessTypes.InAssemblyContaining<T>()` became `FromAssemblyContaining<T>()`, `OrderingPartitionId.Named(name)` became
  `FromName(name)`, and `ISerializationSamples.In(folder, …)` became `FromFolder(folder, …)`.
- **New snames are spelled in American English.**
- **`ReadOnly` is two words in a sname,** as in .NET's `IReadOnlyList`: `GetReadonlyCopyOfVersion` became
  `GetReadOnlyCopyOfVersion`. The user: "If .NET itself is unable to spell readonly, we do what .NET does".
- **A rename changes nothing that is stored or sent:** a SQL column, a JSON key, an enum member stored as text, a file's
  name. The stored spelling is a literal: `public const string Id = "Id"; //Not nameof so that code refactoring does not break storage`.
  Nor a literal that is compared with what an installed build wrote, such as a type's stored name in a SQL `LIKE`.
  A stored spelling changes only by a decision of its own, with a changelog entry that says what it breaks.
- **Before a public rename, search the other fprojs' checkouts for the sname as text.** A message or a document can name
  it where no compiler sees it: Compze.DbPool's exception message named `TestDatabaseSchemas.CreatedByTheirUsers`, an
  enum value of Compze.Infrastructure's, and went on naming it after the value was renamed. A fact that asserted the
  message found it. Tell the head of the fproj that has the text.
