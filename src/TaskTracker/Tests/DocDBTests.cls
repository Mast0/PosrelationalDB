/// Юніт-тести (%UnitTest.TestCase) для документного сховища %DocDB.Database (КП №7).
Class TaskTracker.Tests.DocDBTests Extends %UnitTest.TestCase
{

Method OnBeforeAllTests() As %Status
{
    Do ##class(TaskTracker.DocDB.Storage).InitDatabases()
    Do ##class(TaskTracker.DocDB.Storage).SeedData()
    Return $$$OK
}

Method OnAfterAllTests() As %Status
{
    Do ##class(TaskTracker.DocDB.Storage).InitDatabases()
    Do ##class(TaskTracker.DocDB.Storage).SeedData()
    Return $$$OK
}

/// Перевірка наявності 3 колекцій та 4 документів у кожній.
Method TestCollectionsAndDocumentCounts()
{
    For dbName = ##class(TaskTracker.DocDB.Storage).#DEVDB, ##class(TaskTracker.DocDB.Storage).#PROJDB, ##class(TaskTracker.DocDB.Storage).#ITEMDB {
        Do $$$AssertTrue(##class(TaskTracker.DocDB.Storage).DatabaseExists(dbName), "Database exists: "_dbName)
        Set db = ##class(%DocDB.Database).%GetDatabase(dbName)
        Do $$$AssertEquals(db.%Size(), 4, dbName_" contains 4 documents")
    }
}

/// Перевірка вбудованої моделі (ContactInfo у Developer, Sprint у Project, Comment у WorkItem).
Method TestEmbeddedModels()
{
    Set devDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#DEVDB)
    Set devArr = ##class(TaskTracker.DocDB.Storage).ExtractContent(devDb.%FindDocuments())
    Set it = devArr.%GetIterator()
    While it.%GetNext(.idx, .entry) {
        Set doc = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(entry)
        Do $$$AssertTrue($IsObject(doc.contacts), "Developer has embedded contacts")
        Do $$$AssertTrue(doc.contacts.email '= "", "Embedded ContactInfo.email populated")
    }

    Set projDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#PROJDB)
    Set projArr = ##class(TaskTracker.DocDB.Storage).ExtractContent(projDb.%FindDocuments())
    Set it2 = projArr.%GetIterator()
    While it2.%GetNext(.idx, .entry) {
        Set doc = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(entry)
        Do $$$AssertTrue($IsObject(doc.sprints) && (doc.sprints.%Size() >= 1), "Project has embedded sprints")
        Set firstSpr = doc.sprints.%Get(0)
        Do $$$AssertTrue(firstSpr.number >= 1, "Embedded sprint has number")
        Do $$$AssertTrue(firstSpr.goal '= "", "Embedded sprint has goal")
    }

    Set itemDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#ITEMDB)
    Set itemArr = ##class(TaskTracker.DocDB.Storage).ExtractContent(itemDb.%FindDocuments())
    Set it3 = itemArr.%GetIterator()
    While it3.%GetNext(.idx, .entry) {
        Set doc = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(entry)
        Do $$$AssertTrue($IsObject(doc.comments) && (doc.comments.%Size() >= 1), "WorkItem has embedded comments")
        Set firstComment = doc.comments.%Get(0)
        Do $$$AssertTrue(firstComment.text '= "", "Embedded comment has text")
        Do $$$AssertTrue(+firstComment.authorId > 0, "Embedded comment references Developer authorId")
    }
}

/// Перевірка нормалізованих посилань між колекціями (Developer та Project/Sprint).
Method TestNormalizedLinks()
{
    Set devDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#DEVDB)
    Set projDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#PROJDB)
    Set itemDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#ITEMDB)

    Set projArr = ##class(TaskTracker.DocDB.Storage).ExtractContent(projDb.%FindDocuments())
    Set pIter = projArr.%GetIterator()
    While pIter.%GetNext(.idx, .entry) {
        Set proj = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(entry)
        Set lead = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(devDb.%GetDocument(proj.teamLeadId))
        Do $$$AssertTrue(lead.fullName '= "", "Project.teamLeadId resolves to Developer")

        Set tIter = proj.teamIds.%GetIterator()
        While tIter.%GetNext(.tIdx, .memberId) {
            Set member = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(devDb.%GetDocument(memberId))
            Do $$$AssertTrue(member.corporateId '= "", "Project.teamIds member resolves to Developer")
        }

        Set sIter = proj.sprints.%GetIterator()
        While sIter.%GetNext(.sIdx, .sp) {
            Set sm = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(devDb.%GetDocument(sp.scrumMasterId))
            Do $$$AssertTrue(sm.fullName '= "", "Sprint.scrumMasterId resolves to Developer")
        }
    }

    Set itemArr = ##class(TaskTracker.DocDB.Storage).ExtractContent(itemDb.%FindDocuments())
    Set wIter = itemArr.%GetIterator()
    While wIter.%GetNext(.idx, .entry) {
        Set item = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(entry)
        Set assignee = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(devDb.%GetDocument(item.assigneeId))
        Do $$$AssertTrue(assignee.fullName '= "", "WorkItem.assigneeId resolves to Developer")

        Set proj = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(projDb.%GetDocument(item.sprintRef.projectId))
        Do $$$AssertEquals(proj.key, item.sprintRef.projectKey, "WorkItem.sprintRef resolves to matching Project")

        Set foundSprint = 0
        Set spIter = proj.sprints.%GetIterator()
        While spIter.%GetNext(.sIdx, .sp) {
            If sp.number = item.sprintRef.sprintNumber {
                Set foundSprint = 1
                Quit
            }
        }
        Do $$$AssertTrue(foundSprint, "WorkItem.sprintRef.sprintNumber exists in embedded Project.sprints")

        Set cIter = item.comments.%GetIterator()
        While cIter.%GetNext(.cIdx, .cm) {
            Set author = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(devDb.%GetDocument(cm.authorId))
            Do $$$AssertTrue(author.fullName '= "", "Comment.authorId resolves to Developer")
        }
    }
}

/// Перевірка вибірки документів через %FindDocuments із кількома умовами.
Method TestFindDocumentsQuery()
{
    Set itemDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#ITEMDB)
    Set featInProg = ##class(TaskTracker.DocDB.Storage).ExtractContent(itemDb.%FindDocuments([["itemType","FeatureTask","="],["status","InProgress","="]]))
    Do $$$AssertEquals(featInProg.%Size(), 1, "FindDocuments finds 1 InProgress FeatureTask")
    Set firstFeat = ##class(TaskTracker.DocDB.Storage).UnwrapDoc(featInProg.%Get(0))
    Do $$$AssertEquals(firstFeat.code, "FEAT-1", "Matched FeatureTask code is FEAT-1")

    Set devDb = ##class(%DocDB.Database).%GetDatabase(##class(TaskTracker.DocDB.Storage).#DEVDB)
    Set backendDevs = ##class(TaskTracker.DocDB.Storage).ExtractContent(devDb.%FindDocuments([["role","role2","="],["hourlyRate",150,">="]]))
    Do $$$AssertEquals(backendDevs.%Size(), 1, "FindDocuments finds 1 role2 developer >= 150")
}

/// Точка запуску тестів документного сховища із термінала IRIS.
ClassMethod RunAll() As %Status
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }
    Set ^UnitTestRoot = "/opt/irisapp/src/TaskTracker"
    Return ##class(%UnitTest.Manager).RunTest("Tests:TaskTracker.Tests.DocDBTests", "/noload/norecursive/nodelete")
}

}
