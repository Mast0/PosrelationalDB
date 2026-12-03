/// Документне сховище предметної області TaskTracker на базі InterSystems IRIS %DocDB.Database.
/// Поєднує вбудовану модель (ContactInfo, Sprint, Comment) та нормалізовану модель (посилання на Developer і Sprint).
Class TaskTracker.DocDB.Storage
{

Parameter DEVDB = "TaskTrackerDoc.Developers";

Parameter PROJDB = "TaskTrackerDoc.Projects";

Parameter ITEMDB = "TaskTrackerDoc.WorkItems";

/// Перевірка існування колекції %DocDB.Database за назвою.
ClassMethod DatabaseExists(dbName As %String) As %Boolean
{
    Try {
        Set db = ##class(%DocDB.Database).%GetDatabase(dbName)
        Return $IsObject(db)
    } Catch {
        Return 0
    }
}

/// Видалення всіх трьох колекцій документного сховища, якщо вони існують.
ClassMethod DropAll()
{
    For dbName = ..#ITEMDB, ..#PROJDB, ..#DEVDB {
        If ..DatabaseExists(dbName) {
            Do ##class(%DocDB.Database).%DropDatabase(dbName)
        }
    }
    Quit
}

/// Створення колекцій %DocDB.Database та індексованих властивостей.
ClassMethod InitDatabases() As %Status
{
    Do ..DropAll()

    Set devDb = ##class(%DocDB.Database).%CreateDatabase(..#DEVDB)
    Do devDb.%CreateProperty("corporateId", "%String", "$.corporateId", 1)
    Do devDb.%CreateProperty("fullName", "%String", "$.fullName", 0)
    Do devDb.%CreateProperty("role", "%String", "$.role", 0)
    Do devDb.%CreateProperty("hourlyRate", "%Numeric", "$.hourlyRate", 0)

    Set projDb = ##class(%DocDB.Database).%CreateDatabase(..#PROJDB)
    Do projDb.%CreateProperty("projectKey", "%String", "$.key", 1)
    Do projDb.%CreateProperty("name", "%String", "$.name", 0)
    Do projDb.%CreateProperty("allocatedBudget", "%Numeric", "$.allocatedBudget", 0)
    Do projDb.%CreateProperty("teamLeadId", "%Integer", "$.teamLeadId", 0)

    Set itemDb = ##class(%DocDB.Database).%CreateDatabase(..#ITEMDB)
    Do itemDb.%CreateProperty("code", "%String", "$.code", 1)
    Do itemDb.%CreateProperty("itemType", "%String", "$.itemType", 0)
    Do itemDb.%CreateProperty("status", "%String", "$.status", 0)
    Do itemDb.%CreateProperty("priority", "%String", "$.priority", 0)
    Do itemDb.%CreateProperty("assigneeId", "%Integer", "$.assigneeId", 0)
    Do itemDb.%CreateProperty("projectId", "%Integer", "$.sprintRef.projectId", 0)
    Do itemDb.%CreateProperty("sprintNumber", "%Integer", "$.sprintRef.sprintNumber", 0)
    Do itemDb.%CreateProperty("estimatedCost", "%Numeric", "$.estimatedCost", 0)

    Return $$$OK
}

/// Допоміжний конструктор вбудованого об'єкта контактів (ContactInfo).
ClassMethod MakeContacts(email As %String, phone As %String, telegram As %String) As %DynamicObject
{
    Set contacts = {}
    Set contacts.email = email
    Set contacts.phone = phone
    Set contacts.telegram = telegram
    Return contacts
}

/// Допоміжний конструктор вбудованого документа спринту (parent-children у Project).
ClassMethod MakeSprint(number As %Integer, goal As %String, startDate As %String, endDate As %String, capacityHours As %Numeric, durationDays As %Integer, scrumMasterId As %Integer) As %DynamicObject
{
    Set spr = {}
    Set spr.number = number
    Set spr.goal = goal
    Set spr.startDate = startDate
    Set spr.endDate = endDate
    Set spr.capacityHours = capacityHours
    Set spr.durationDays = durationDays
    Set spr.scrumMasterId = scrumMasterId
    Return spr
}

/// Допоміжний конструктор вбудованого коментаря (parent-children у WorkItem).
ClassMethod MakeComment(text As %String, createdAt As %String, isInternal As %Boolean, authorId As %Integer) As %DynamicObject
{
    Set cm = {}
    Set cm.text = text
    Set cm.createdAt = createdAt
    Set cm.isInternal = isInternal
    Set cm.authorId = authorId
    Return cm
}

/// Допоміжний конструктор базових полів документа задачі (WorkItem) із потоками та нормалізованими посиланнями.
ClassMethod MakeBaseWorkItem(code As %String, itemType As %String, title As %String, status As %String, priority As %String, baseHours As %Numeric, createdAt As %String, tags As %DynamicArray, specText As %String, fileName As %String, rawBytes As %String, estimatedCost As %Numeric, assigneeId As %Integer, projectId As %Integer, projectKey As %String, sprintNumber As %Integer) As %DynamicObject
{
    Set item = {}
    Set item.code = code
    Set item.itemType = itemType
    Set item.title = title
    Set item.status = status
    Set item.priority = priority
    Set item.baseHours = baseHours
    Set item.createdAt = createdAt
    Set item.tags = tags
    Set item.detailedSpec = specText

    Set attach = {}
    Set attach.fileName = fileName
    Set attach.encoding = "base64"
    Set attach.data = $System.Encryption.Base64Encode(rawBytes)
    Set item.attachment = attach

    Set item.estimatedCost = estimatedCost
    Set item.assigneeId = assigneeId

    Set sprRef = {}
    Set sprRef.projectId = projectId
    Set sprRef.projectKey = projectKey
    Set sprRef.sprintNumber = sprintNumber
    Set item.sprintRef = sprRef
    Set item.comments = []
    Return item
}

/// Заповнення всіх трьох колекцій (по 4 документи в кожній).
ClassMethod SeedData() As %Status
{
    Set devDb = ##class(%DocDB.Database).%GetDatabase(..#DEVDB)
    Set projDb = ##class(%DocDB.Database).%GetDatabase(..#PROJDB)
    Set itemDb = ##class(%DocDB.Database).%GetDatabase(..#ITEMDB)

    // 1. Колекція Developers (4 документи з вбудованим ContactInfo)
    Set dev1 = {
        "corporateId": "DEV-1",
        "fullName": "test1",
        "role": "role1",
        "hourlyRate": 100,
        "yearsOfExperience": 1,
        "skillLevels": {"skill1": 8, "skill2": 9}
    }
    Set dev1.contacts = ..MakeContacts("test1@example.com", "+380000000001", "@test1")
    Set devIds(1) = +devDb.%SaveDocument(dev1).%DocumentId

    Set dev2 = {
        "corporateId": "DEV-2",
        "fullName": "test2",
        "role": "role2",
        "hourlyRate": 200,
        "yearsOfExperience": 2,
        "skillLevels": {"skill1": 7, "skill3": 10}
    }
    Set dev2.contacts = ..MakeContacts("test2@example.com", "+380000000002", "@test2")
    Set devIds(2) = +devDb.%SaveDocument(dev2).%DocumentId

    Set dev3 = {
        "corporateId": "DEV-3",
        "fullName": "test3",
        "role": "role3",
        "hourlyRate": 300,
        "yearsOfExperience": 3,
        "skillLevels": {"skill2": 6, "skill4": 8}
    }
    Set dev3.contacts = ..MakeContacts("test3@example.com", "+380000000003", "@test3")
    Set devIds(3) = +devDb.%SaveDocument(dev3).%DocumentId

    Set dev4 = {
        "corporateId": "DEV-4",
        "fullName": "test4",
        "role": "role4",
        "hourlyRate": 400,
        "yearsOfExperience": 4,
        "skillLevels": {"skill3": 9, "skill4": 7}
    }
    Set dev4.contacts = ..MakeContacts("test4@example.com", "+380000000004", "@test4")
    Set devIds(4) = +devDb.%SaveDocument(dev4).%DocumentId

    // 2. Колекція Projects (4 документи з нормалізованими посиланнями на Developer та вбудованими Sprint)
    Set p1 = {"key": "PROJ1", "name": "test1", "allocatedBudget": 10000}
    Set p1.teamLeadId = devIds(1)
    Set p1.teamIds = [ (devIds(1)), (devIds(2)), (devIds(3)) ]
    Set p1.sprints = []
    Do p1.sprints.%Push(..MakeSprint(1, "test1", "2026-11-01", "2026-11-15", 40, 14, devIds(1)))
    Do p1.sprints.%Push(..MakeSprint(2, "test2", "2026-11-16", "2026-11-30", 50, 14, devIds(2)))
    Set projIds(1) = +projDb.%SaveDocument(p1).%DocumentId

    Set p2 = {"key": "PROJ2", "name": "test2", "allocatedBudget": 20000}
    Set p2.teamLeadId = devIds(2)
    Set p2.teamIds = [ (devIds(2)), (devIds(3)), (devIds(4)) ]
    Set p2.sprints = []
    Do p2.sprints.%Push(..MakeSprint(1, "test2", "2026-11-05", "2026-11-19", 60, 14, devIds(2)))
    Set projIds(2) = +projDb.%SaveDocument(p2).%DocumentId

    Set p3 = {"key": "PROJ3", "name": "test3", "allocatedBudget": 30000}
    Set p3.teamLeadId = devIds(3)
    Set p3.teamIds = [ (devIds(1)), (devIds(3)) ]
    Set p3.sprints = []
    Do p3.sprints.%Push(..MakeSprint(1, "test3", "2026-11-10", "2026-11-24", 70, 14, devIds(3)))
    Set projIds(3) = +projDb.%SaveDocument(p3).%DocumentId

    Set p4 = {"key": "PROJ4", "name": "test4", "allocatedBudget": 40000}
    Set p4.teamLeadId = devIds(4)
    Set p4.teamIds = [ (devIds(4)), (devIds(2)) ]
    Set p4.sprints = []
    Do p4.sprints.%Push(..MakeSprint(1, "test4", "2026-11-12", "2026-11-26", 80, 14, devIds(4)))
    Set projIds(4) = +projDb.%SaveDocument(p4).%DocumentId

    // 3. Колекція WorkItems (4 поліморфні документи з нормалізованими посиланнями та вбудованими Comment)
    Set w1 = ..MakeBaseWorkItem("FEAT-1", "FeatureTask", "test1", "InProgress", "High", 5, "2026-11-16", ["tag1", "tag2"], "spec text test1", "file1.txt", "DATA1", 1000, devIds(2), projIds(1), "PROJ1", 2)
    Set w1.storyPoints = 5
    Set w1.isCustomerFacing = 1
    Set w1.acceptanceCriteria = ["criteria1", "criteria2"]
    Do w1.comments.%Push(..MakeComment("test1", "2026-11-17 10:15:00", 0, devIds(1)))
    Do w1.comments.%Push(..MakeComment("test2", "2026-11-17 14:40:00", 1, devIds(3)))
    Do itemDb.%SaveDocument(w1)

    Set w2 = ..MakeBaseWorkItem("FEAT-2", "FeatureTask", "test2", "Done", "Medium", 8, "2026-11-06", ["tag2", "tag3"], "spec text test2", "file2.txt", "DATA2", 1600, devIds(2), projIds(2), "PROJ2", 1)
    Set w2.storyPoints = 8
    Set w2.isCustomerFacing = 0
    Set w2.acceptanceCriteria = ["criteria2", "criteria3"]
    Do w2.comments.%Push(..MakeComment("test2", "2026-11-18 16:05:00", 0, devIds(3)))
    Do itemDb.%SaveDocument(w2)

    Set w3 = ..MakeBaseWorkItem("BUG-1", "BugReport", "test3", "InReview", "Critical", 3, "2026-11-14", ["tag3", "tag4"], "spec text test3", "file3.txt", "DATA3", 1200, devIds(4), projIds(4), "PROJ4", 1)
    Set w3.severity = "Critical"
    Set w3.affectedVersion = "v1.0"
    Set w3.rootCause = "cause1"
    Set w3.reproductionSteps = ["step1", "step2"]
    Do w3.comments.%Push(..MakeComment("test3", "2026-11-15 11:20:00", 0, devIds(4)))
    Do itemDb.%SaveDocument(w3)

    Set w4 = ..MakeBaseWorkItem("DEBT-1", "TechDebtTask", "test4", "Todo", "Low", 6, "2026-11-11", ["tag4", "tag1"], "spec text test4", "file4.txt", "DATA4", 1800, devIds(3), projIds(3), "PROJ3", 1)
    Set w4.affectedModule = "module1"
    Set w4.maintainabilityGain = 7
    Set w4.impactedFiles = ["file1.cls", "file2.cls"]
    Do w4.comments.%Push(..MakeComment("test4", "2026-11-12 09:30:00", 1, devIds(1)))
    Do itemDb.%SaveDocument(w4)

    Return $$$OK
}

/// Витягує масив елементів із результату %FindDocuments.
ClassMethod ExtractContent(findResult As %DynamicAbstractObject) As %DynamicArray
{
    If '$IsObject(findResult) {
        Return []
    }
    If findResult.%IsA("%Library.DynamicObject") && findResult.%IsDefined("content") {
        Return findResult.content
    }
    Return findResult
}

/// Розпаковує об'єкт документа з %Doc або повертає сам об'єкт.
ClassMethod UnwrapDoc(rawDoc As %DynamicAbstractObject) As %DynamicObject
{
    If '$IsObject(rawDoc) {
        Return {}
    }
    Set doc = $Select(rawDoc.%IsDefined("%Doc"):rawDoc."%Doc", 1:rawDoc)
    If '$IsObject(doc) && (doc '= "") {
        Set doc = ##class(%Library.DynamicAbstractObject).%FromJSON(doc)
    }
    Return doc
}

/// Виводить усі документи зазначеної колекції з форматуванням JSON.
ClassMethod PrintCollection(dbName As %String, title As %String) As %Integer
{
    Write !,"=== Колекція: ",title," (",dbName,") ===",!
    Set db = ##class(%DocDB.Database).%GetDatabase(dbName)
    Set res = db.%FindDocuments()
    Set arr = ..ExtractContent(res)

    Set formatter = ##class(%JSON.Formatter).%New()
    Set formatter.Indent = 1
    Set formatter.IndentChars = "  "

    Set count = 0
    Set iter = arr.%GetIterator()
    While iter.%GetNext(.idx, .entry) {
        Set count = count + 1
        Set docId = entry."%DocumentId"
        Set doc = ..UnwrapDoc(entry)
        Write !,"[Документ #",count," | %DocumentId=",docId,"]",!
        Do formatter.Format(doc)
        Write !
    }
    Write "Всього документів у колекції: ",count,!
    Return count
}

/// Виведення всіх документів усіх 3 колекцій.
ClassMethod PrintAll()
{
    Do ..PrintCollection(..#DEVDB, "Розробники (вбудований ContactInfo)")
    Do ..PrintCollection(..#PROJDB, "Проєкти (нормалізовані Developer, вбудовані Sprint)")
    Do ..PrintCollection(..#ITEMDB, "Задачі (нормалізовані Developer/Sprint, вбудовані Comment)")
    Quit
}

/// Демонстрація розіменування нормалізованих зв'язків між колекціями.
ClassMethod PrintResolvedLinks()
{
    Write !,"=== Розіменування нормалізованих зв'язків між колекціями ===",!
    Set devDb = ##class(%DocDB.Database).%GetDatabase(..#DEVDB)
    Set projDb = ##class(%DocDB.Database).%GetDatabase(..#PROJDB)
    Set itemDb = ##class(%DocDB.Database).%GetDatabase(..#ITEMDB)

    Set res = itemDb.%FindDocuments()
    Set items = ..ExtractContent(res)
    Set iter = items.%GetIterator()
    While iter.%GetNext(.idx, .entry) {
        Set item = ..UnwrapDoc(entry)
        Set assignee = ..UnwrapDoc(devDb.%GetDocument(item.assigneeId))
        Set proj = ..UnwrapDoc(projDb.%GetDocument(item.sprintRef.projectId))

        Set sprintGoal = ""
        Set spIter = proj.sprints.%GetIterator()
        While spIter.%GetNext(.sIdx, .sp) {
            If sp.number = item.sprintRef.sprintNumber {
                Set sprintGoal = sp.goal
                Quit
            }
        }

        Write "  ",item.code," [",item.itemType," | ",item.status,"]: ",item.title,!
        Write "    Виконавець: ",assignee.fullName," (",assignee.contacts.email,")",!
        Write "    Проєкт/Спринт: ",proj.key," — ",proj.name," | Спринт #",item.sprintRef.sprintNumber," (",sprintGoal,")",!
        Set cIter = item.comments.%GetIterator()
        While cIter.%GetNext(.cIdx, .cm) {
            Set author = ..UnwrapDoc(devDb.%GetDocument(cm.authorId))
            Write "    Коментар (",author.fullName,"): ",cm.text,!
        }
    }
    Quit
}

/// Демонстрація вибірки документів через %FindDocuments із кількома умовами.
ClassMethod DemoFind()
{
    Write !,"=== Запити до документного сховища (%FindDocuments) ===",!
    Set itemDb = ##class(%DocDB.Database).%GetDatabase(..#ITEMDB)
    Set itemsRes = ..ExtractContent(itemDb.%FindDocuments([["itemType","FeatureTask","="],["status","InProgress","="]]))
    Write "  FeatureTask у статусі InProgress:",!
    Set it = itemsRes.%GetIterator()
    While it.%GetNext(.k, .entry) {
        Set d = ..UnwrapDoc(entry)
        Write "    ID=",entry."%DocumentId"," | ",d.code,": ",d.title," (StoryPoints=",d.storyPoints,")",!
    }

    Set devDb = ##class(%DocDB.Database).%GetDatabase(..#DEVDB)
    Set devsRes = ..ExtractContent(devDb.%FindDocuments([["role","role2","="],["hourlyRate",150,">="]]))
    Write "  Розробники з role='role2' та ставкою >= 150:",!
    Set it2 = devsRes.%GetIterator()
    While it2.%GetNext(.k, .entry) {
        Set d = ..UnwrapDoc(entry)
        Write "    ID=",entry."%DocumentId"," | ",d.corporateId," — ",d.fullName," (",d.hourlyRate," грн/год)",!
    }
    Quit
}

/// створення БД, заповнення по 4 документи в колекцію, друк усіх документів і зв'язків.
ClassMethod Run()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    Do ..InitDatabases()
    Do ..SeedData()
    Do ..PrintAll()
    Do ..PrintResolvedLinks()
    Do ..DemoFind()
    Quit
}

}
