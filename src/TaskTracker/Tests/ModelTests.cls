/// Набір юніт-тестів (%UnitTest.TestCase) для моделі TaskTracker.
Class TaskTracker.Tests.ModelTests Extends %UnitTest.TestCase
{

Method OnBeforeAllTests() As %Status
{
    Do ##class(TaskTracker.Model.Demo).ClearAll()
    Return $$$OK
}

Method OnBeforeOneTest(testname As %String) As %Status
{
    Do ##class(TaskTracker.Model.Demo).ClearAll()
    Do ##class(TaskTracker.Model.WorkItem).ClearAuditLog()
    Return $$$OK
}

Method OnAfterAllTests() As %Status
{
    Do ##class(TaskTracker.Model.Demo).ClearAll()
    Do ##class(TaskTracker.Model.WorkItem).ClearAuditLog()
    Return $$$OK
}

/// Допоміжне створення валідного розробника.
Method CreateDev(cid As %String, rate As %Numeric = 150) As TaskTracker.Model.Developer
{
    Set dev = ##class(TaskTracker.Model.Developer).%New()
    Set dev.CorporateId = cid
    Set dev.FullName = "Name "_cid
    Set dev.Role = "Backend Developer"
    Set dev.HourlyRate = rate
    Set dev.YearsOfExperience = 4
    Set dev.Contacts.Email = $ZConvert(cid, "L")_"@kpi.ua"
    Set dev.Contacts.Phone = "+380501112233"
    Set dev.Contacts.Telegram = "@"_$ZConvert(cid, "L")
    Do dev.SkillLevels.SetAt(9, "ObjectScript")
    Quit dev
}

/// Допоміжне створення валідного проєкту.
Method CreateProj(key As %String, lead As TaskTracker.Model.Developer) As TaskTracker.Model.Project
{
    Set proj = ##class(TaskTracker.Model.Project).%New()
    Set proj.Key = key
    Set proj.Name = "Project "_key
    Set proj.AllocatedBudget = 50000
    Set proj.TeamLead = lead
    Do proj.Team.Insert(lead)
    Quit proj
}

/// Допоміжне створення валідного спринту.
Method CreateSprint(proj As TaskTracker.Model.Project, num As %Integer, sm As TaskTracker.Model.Developer) As TaskTracker.Model.Sprint
{
    Set spr = ##class(TaskTracker.Model.Sprint).%New()
    Set spr.Number = num
    Set spr.Goal = "Goal "_num
    Set spr.StartDate = $ZDateH("2026-11-01", 3)
    Set spr.EndDate = $ZDateH("2026-11-15", 3)
    Set spr.CapacityHours = 40
    Set spr.ScrumMaster = sm
    Set spr.Project = proj
    Quit spr
}

/// Перевірка створення, збереження та зчитування об'єктів усіх конкретних класів.
Method TestObjectCreation()
{
    Set dev = ..CreateDev("DEV-U1", 120)
    Do $$$AssertTrue($IsObject(dev), "Developer created in memory")
    Do $$$AssertStatusOK(dev.%Save(), "Developer saved")

    Set proj = ..CreateProj("PRJ-U1", dev)
    Do $$$AssertStatusOK(proj.%Save(), "Project saved")

    Set spr = ..CreateSprint(proj, 1, dev)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "FEAT-U1"
    Set feat.Title = "Feature test"
    Set feat.Status = "Todo"
    Set feat.Priority = "High"
    Set feat.BaseHours = 10
    Set feat.CreatedAt = $ZDateH("2026-11-02", 3)
    Set feat.Assignee = dev
    Set feat.Sprint = spr
    Set feat.StoryPoints = 5
    Set feat.IsCustomerFacing = 1
    Do feat.Tags.Insert("api")
    Do feat.AcceptanceCriteria.Insert("Works")
    Do feat.DetailedSpec.WriteLine("Spec body")
    Do feat.Attachment.Write($Char(65,66,67))
    Do $$$AssertStatusOK(feat.%Save(), "FeatureTask saved")

    Set bug = ##class(TaskTracker.Model.BugReport).%New()
    Set bug.Code = "BUG-U1"
    Set bug.Title = "Bug test"
    Set bug.Status = "InProgress"
    Set bug.Priority = "Critical"
    Set bug.BaseHours = 4
    Set bug.Sprint = spr
    Set bug.Severity = "Critical"
    Set bug.AffectedVersion = "v1.0"
    Do bug.ReproductionSteps.Insert("Step 1")
    Do $$$AssertStatusOK(bug.%Save(), "BugReport saved")

    Set debt = ##class(TaskTracker.Model.TechDebtTask).%New()
    Set debt.Code = "DEBT-U1"
    Set debt.Title = "Debt test"
    Set debt.Status = "Todo"
    Set debt.Priority = "Low"
    Set debt.BaseHours = 6
    Set debt.Sprint = spr
    Set debt.AffectedModule = "Core"
    Set debt.MaintainabilityGain = 8
    Do debt.ImpactedFiles.Insert("WorkItem.cls")
    Do $$$AssertStatusOK(debt.%Save(), "TechDebtTask saved")

    Set comm = ##class(TaskTracker.Model.Comment).%New()
    Set comm.Text = "Initial comment"
    Set comm.CreatedAt = $ZDateTime($Horolog, 3)
    Set comm.IsInternal = 0
    Set comm.Author = dev
    Set comm.WorkItem = feat
    Do $$$AssertStatusOK(comm.%Save(), "Comment saved")

    Set opened = ##class(TaskTracker.Model.FeatureTask).%OpenId(feat.%Id())
    Do $$$AssertTrue($IsObject(opened), "FeatureTask reopened from DB")
    Do $$$AssertEquals(opened.Code, "FEAT-U1", "Code persisted")
    Do $$$AssertEquals(opened.Tags.GetAt(1), "api", "List tag persisted")
    Do $$$AssertEquals(opened.Attachment.Size, 3, "Binary stream persisted")
    Do $$$AssertEquals(opened.Assignee.Contacts.Email, "dev-u1@kpi.ua", "Serial object persisted")
}

/// Перевірка обов'язкових ([Required]) та унікальних ([Unique]) властивостей.
Method TestRequiredAndUniqueProperties()
{
    Set badDev = ##class(TaskTracker.Model.Developer).%New()
    Do $$$AssertStatusNotOK(badDev.%Save(), "Developer without required fields fails")

    Set dev = ..CreateDev("DEV-UNIQ", 150)
    Do $$$AssertStatusOK(dev.%Save(), "First Developer with DEV-UNIQ saved")

    Set dupDev = ..CreateDev("DEV-UNIQ", 180)
    Do $$$AssertStatusNotOK(dupDev.%Save(), "Duplicate CorporateId fails")

    Set badProj = ##class(TaskTracker.Model.Project).%New()
    Set badProj.Name = "No Key Project"
    Do $$$AssertStatusNotOK(badProj.%Save(), "Project without required Key fails")

    Set proj1 = ..CreateProj("KEY-1", dev)
    Do $$$AssertStatusOK(proj1.%Save(), "First Project saved")
    Set proj2 = ..CreateProj("KEY-1", dev)
    Do $$$AssertStatusNotOK(proj2.%Save(), "Duplicate Project Key fails")

    Set spr = ..CreateSprint(proj1, 1, dev)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "SAME-CODE"
    Set feat.Title = "Feat"
    Set feat.Status = "Todo"
    Set feat.StoryPoints = 3
    Set feat.Sprint = spr
    Do $$$AssertStatusOK(feat.%Save(), "FeatureTask with SAME-CODE saved")

    Set dupBug = ##class(TaskTracker.Model.BugReport).%New()
    Set dupBug.Code = "SAME-CODE"
    Set dupBug.Title = "Bug"
    Set dupBug.Status = "Todo"
    Set dupBug.Severity = "Major"
    Set dupBug.Sprint = spr
    Do $$$AssertStatusNotOK(dupBug.%Save(), "Duplicate WorkItem Code across subclasses fails")
}

/// Перевірка обмежень властивостей (MINVAL, MAXVAL, MINLEN, VALUELIST).
Method TestConstrainedProperties()
{
    Set dev = ..CreateDev("DEV-C1", 5)
    Do $$$AssertStatusNotOK(dev.%Save(), "HourlyRate below MINVAL=10 fails")
    Set dev.HourlyRate = 10001
    Do $$$AssertStatusNotOK(dev.%Save(), "HourlyRate above MAXVAL=10000 fails")
    Set dev.HourlyRate = 250
    Do $$$AssertStatusOK(dev.%Save(), "Valid HourlyRate=250 succeeds")

    Set proj = ..CreateProj("A", dev)
    Do $$$AssertStatusNotOK(proj.%Save(), "Project Key shorter than MINLEN=2 fails")
    Set proj.Key = "AB"
    Do $$$AssertStatusOK(proj.%Save(), "Valid Project Key=AB succeeds")

    Set spr = ..CreateSprint(proj, 1, dev)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "FEAT-C1"
    Set feat.Title = "Constraint test"
    Set feat.Status = "InvalidStatus"
    Set feat.StoryPoints = 5
    Set feat.Sprint = spr
    Do $$$AssertStatusNotOK(feat.%Save(), "Status outside VALUELIST fails")

    Set feat.Status = "Todo"
    Set feat.StoryPoints = 30
    Do $$$AssertStatusNotOK(feat.%Save(), "StoryPoints above MAXVAL=21 fails")

    Set feat.StoryPoints = 8
    Do $$$AssertStatusOK(feat.%Save(), "Valid constrained FeatureTask succeeds")

    Set bug = ##class(TaskTracker.Model.BugReport).%New()
    Set bug.Code = "BUG-C1"
    Set bug.Title = "Bug constraint"
    Set bug.Status = "Todo"
    Set bug.Severity = "Unknown"
    Set bug.Sprint = spr
    Do $$$AssertStatusNotOK(bug.%Save(), "Severity outside VALUELIST fails")
    Set bug.Severity = "Blocker"
    Do $$$AssertStatusOK(bug.%Save(), "Valid constrained BugReport succeeds")

    Set debt = ##class(TaskTracker.Model.TechDebtTask).%New()
    Set debt.Code = "DEBT-C1"
    Set debt.Title = "Debt constraint"
    Set debt.Status = "Todo"
    Set debt.AffectedModule = "Storage"
    Set debt.MaintainabilityGain = 15
    Set debt.Sprint = spr
    Do $$$AssertStatusNotOK(debt.%Save(), "MaintainabilityGain above MAXVAL=10 fails")
    Set debt.MaintainabilityGain = 9
    Do $$$AssertStatusOK(debt.%Save(), "Valid constrained TechDebtTask succeeds")
}

/// Перевірка відношень parent-children, one-many та обчислюваних властивостей (об'єкт + SQL).
Method TestRelationshipsAndCalculated()
{
    Set dev = ..CreateDev("DEV-R1", 150)
    Do $$$AssertStatusOK(dev.%Save(), "Developer saved")
    Set proj = ..CreateProj("REL1", dev)
    Do $$$AssertStatusOK(proj.%Save(), "Project saved")
    Set spr = ..CreateSprint(proj, 10, dev)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "REL-1"
    Set feat.Title = "Calc check"
    Set feat.Status = "InProgress"
    Set feat.BaseHours = 8
    Set feat.Assignee = dev
    Set feat.Sprint = spr
    Set feat.StoryPoints = 5
    Do $$$AssertStatusOK(feat.%Save(), "FeatureTask saved")

    Set comm = ##class(TaskTracker.Model.Comment).%New()
    Set comm.Text = "Check relation"
    Set comm.Author = dev
    Set comm.WorkItem = feat
    Do $$$AssertStatusOK(comm.%Save(), "Comment saved")

    Set reopenedProj = ##class(TaskTracker.Model.Project).%OpenId(proj.%Id())
    Set reopenedSpr = ##class(TaskTracker.Model.Sprint).%OpenId(spr.%Id())
    Set reopenedFeat = ##class(TaskTracker.Model.WorkItem).%OpenId(feat.%Id())

    Do $$$AssertEquals(reopenedProj.Sprints.Count(), 1, "Project has 1 child Sprint")
    Do $$$AssertEquals(reopenedSpr.Items.Count(), 1, "Sprint has 1 many WorkItem")
    Do $$$AssertEquals(reopenedFeat.Comments.Count(), 1, "WorkItem has 1 child Comment")
    Do $$$AssertEquals(reopenedSpr.DurationDays, 14, "Calculated DurationDays via getter = 14")
    Do $$$AssertEquals(reopenedFeat.EstimatedCost, 1200, "Calculated EstimatedCost via getter = 1200")

    Set rs1 = ##class(%SQL.Statement).%ExecDirect(, "SELECT DurationDays FROM TaskTracker_Model.Sprint WHERE ID = ?", spr.%Id())
    Do $$$AssertTrue(rs1.%Next(), "SQL row returned for Sprint")
    Do $$$AssertEquals(rs1.%GetData(1), 14, "Calculated DurationDays via SQL = 14")

    Set rs2 = ##class(%SQL.Statement).%ExecDirect(, "SELECT EstimatedCost FROM TaskTracker_Model.WorkItem WHERE ID = ?", feat.%Id())
    Do $$$AssertTrue(rs2.%Next(), "SQL row returned for WorkItem")
    Do $$$AssertEquals(rs2.%GetData(1), 1200, "Calculated EstimatedCost via SQL = 1200")
}

/// Перевірка видалення об'єктів із відношеннями one-many (NO ACTION) та parent-children (CASCADE).
Method TestDeleteWithRelationships()
{
    Set dev = ..CreateDev("DEV-D1", 100)
    Do $$$AssertStatusOK(dev.%Save(), "Developer saved")
    Set proj = ..CreateProj("DEL1", dev)
    Do $$$AssertStatusOK(proj.%Save(), "Project saved")
    Set spr = ..CreateSprint(proj, 1, dev)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "DEL-WI1"
    Set feat.Title = "Linked item"
    Set feat.Status = "Todo"
    Set feat.Sprint = spr
    Set feat.StoryPoints = 3
    Do $$$AssertStatusOK(feat.%Save(), "FeatureTask saved")

    Set comm = ##class(TaskTracker.Model.Comment).%New()
    Set comm.Text = "Child comment"
    Set comm.Author = dev
    Set comm.WorkItem = feat
    Do $$$AssertStatusOK(comm.%Save(), "Comment saved")

    Set sprId = spr.%Id()
    Set featId = feat.%Id()
    Set commId = comm.%Id()
    Set projId = proj.%Id()

    // 1. one-many: не можна видалити Sprint, поки на нього посилається WorkItem
    Set sc = ##class(TaskTracker.Model.Sprint).%DeleteId(sprId)
    Do $$$AssertStatusNotOK(sc, "Deleting Sprint with linked WorkItem (one-many) is blocked")
    Do $$$AssertTrue(##class(TaskTracker.Model.Sprint).%ExistsId(sprId), "Sprint still exists after blocked delete")

    // 2. parent-children (WorkItem -> Comment): видалення WorkItem каскадно видаляє Comment
    Set sc = ##class(TaskTracker.Model.WorkItem).%DeleteId(featId)
    Do $$$AssertStatusOK(sc, "Deleting WorkItem with child Comment succeeds")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.WorkItem).%ExistsId(featId), "WorkItem deleted")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.Comment).%ExistsId(commId), "Child Comment cascade-deleted")

    // 3. parent-children (Project -> Sprint): тепер без задач Project каскадно видаляє Sprint
    Set sc = ##class(TaskTracker.Model.Project).%DeleteId(projId)
    Do $$$AssertStatusOK(sc, "Deleting Project with child Sprint succeeds after tasks removed")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.Project).%ExistsId(projId), "Project deleted")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.Sprint).%ExistsId(sprId), "Child Sprint cascade-deleted")
}

/// Перевірка видалення окремого об'єкта.
Method TestObjectDeletion()
{
    Set dev = ..CreateDev("DEV-DEL", 120)
    Do $$$AssertStatusOK(dev.%Save(), "Developer saved")
    Set devId = dev.%Id()
    Do $$$AssertTrue(##class(TaskTracker.Model.Developer).%ExistsId(devId), "Developer exists in DB")

    Set sc = ##class(TaskTracker.Model.Developer).%DeleteId(devId)
    Do $$$AssertStatusOK(sc, "Developer deleted via %DeleteId")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.Developer).%ExistsId(devId), "Developer no longer exists")
    Do $$$AssertEquals(##class(TaskTracker.Model.Developer).%OpenId(devId), "", "Reopening deleted Developer returns empty")
}

/// Перевірка автоматичної генерації тестових даних для всіх класів моделі.
Method TestAutomaticPopulation()
{
    Set sc = ##class(TaskTracker.Model.PopUtils).PopulateAll(3, 0)
    Do $$$AssertStatusOK(sc, "PopulateAll(3) succeeded")

    Set tables = $ListBuild(
        "TaskTracker_Model.Developer",
        "TaskTracker_Model.Project",
        "TaskTracker_Model.Sprint",
        "TaskTracker_Model.FeatureTask",
        "TaskTracker_Model.BugReport",
        "TaskTracker_Model.TechDebtTask",
        "TaskTracker_Model.Comment"
    )
    For i=1:1:$ListLength(tables) {
        Set tbl = $List(tables, i)
        Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT COUNT(*) FROM "_tbl)
        Do $$$AssertTrue(rs.%Next(), "Count query succeeded for "_tbl)
        Do $$$AssertTrue(rs.%GetData(1) >= 3, tbl_" has >= 3 populated rows")
    }

    Set rsTask = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 1 ID FROM TaskTracker_Model.WorkItem")
    Do $$$AssertTrue(rsTask.%Next(), "Populated WorkItem found")
    Set sampleTask = ##class(TaskTracker.Model.WorkItem).%OpenId(rsTask.%GetData(1))
    Do $$$AssertTrue(sampleTask.DetailedSpec.Size > 0, "Populated DetailedSpec stream is non-empty")
    Do $$$AssertTrue(sampleTask.Attachment.Size > 0, "Populated Attachment stream is non-empty")
    Do $$$AssertTrue(sampleTask.EstimatedCost > 0, "Populated WorkItem EstimatedCost > 0")

    Set rsSpr = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 1 ID FROM TaskTracker_Model.Sprint")
    Do $$$AssertTrue(rsSpr.%Next(), "Populated Sprint found")
    Set sampleSpr = ##class(TaskTracker.Model.Sprint).%OpenId(rsSpr.%GetData(1))
    Do $$$AssertTrue(sampleSpr.DurationDays > 0, "Populated Sprint DurationDays > 0")
}

/// Перевірка IdKey, запитів усіх класів (включно з COS %Query), вбудованого/динамічного SQL, -> та тригера.
Method TestLab6QueriesSqlTriggerAndIdKey()
{
    Set dev1 = ..CreateDev("DEV-L6A", 100)
    Set dev1.Role = "Backend Developer"
    Do $$$AssertStatusOK(dev1.%Save(), "Developer 1 saved")
    Do $$$AssertEquals(dev1.%Id(), "DEV-L6A", "Developer IdKey equals CorporateId")

    Set dev2 = ..CreateDev("DEV-L6B", 300)
    Set dev2.Role = "Backend Developer"
    Do $$$AssertStatusOK(dev2.%Save(), "Developer 2 saved")

    Set proj = ..CreateProj("PRJL6", dev1)
    Set proj.AllocatedBudget = 25000
    Do $$$AssertStatusOK(proj.%Save(), "Project saved")
    Do $$$AssertEquals(proj.%Id(), "PRJL6", "Project IdKey equals Key")

    Set spr = ..CreateSprint(proj, 1, dev1)
    Do $$$AssertStatusOK(spr.%Save(), "Sprint saved")
    Do $$$AssertEquals(spr.%Id(), "PRJL6||1", "Child Sprint ID uses Project IdKey")

    Set feat = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat.Code = "FEAT-L6"
    Set feat.Title = "Lab6 Feature"
    Set feat.Status = "Todo"
    Set feat.BaseHours = 5
    Set feat.Assignee = dev2
    Set feat.Sprint = spr
    Set feat.StoryPoints = 8
    Do $$$AssertStatusOK(feat.%Save(), "FeatureTask saved (EstimatedCost=1500)")

    Set bug = ##class(TaskTracker.Model.BugReport).%New()
    Set bug.Code = "BUG-L6"
    Set bug.Title = "Lab6 Bug"
    Set bug.Status = "InProgress"
    Set bug.BaseHours = 2
    Set bug.Assignee = dev1
    Set bug.Sprint = spr
    Set bug.Severity = "Critical"
    Do $$$AssertStatusOK(bug.%Save(), "BugReport saved (EstimatedCost=200)")

    Set debt = ##class(TaskTracker.Model.TechDebtTask).%New()
    Set debt.Code = "DEBT-L6"
    Set debt.Title = "Lab6 Debt"
    Set debt.Status = "Todo"
    Set debt.BaseHours = 3
    Set debt.Assignee = dev1
    Set debt.Sprint = spr
    Set debt.AffectedModule = "Core"
    Set debt.MaintainabilityGain = 9
    Do $$$AssertStatusOK(debt.%Save(), "TechDebtTask saved (EstimatedCost=300)")

    Set comm = ##class(TaskTracker.Model.Comment).%New()
    Set comm.Text = "Review comment"
    Set comm.CreatedAt = $ZDateTime($Horolog, 3)
    Set comm.Author = dev1
    Set comm.WorkItem = feat
    Do $$$AssertStatusOK(comm.%Save(), "Comment saved")

    // Перевірка класових запитів (%SQLQuery та COS %Query)
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.ContactInfo:Directory"), 2, "ContactInfo:Directory count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.Developer:ByRole", "Backend Developer"), 2, "Developer:ByRole count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.Project:ByMinBudget", 20000), 1, "Project:ByMinBudget count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.Sprint:ByProjectKey", "PRJL6"), 1, "Sprint:ByProjectKey count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.WorkItem:ByStatus", "Todo"), 2, "WorkItem:ByStatus count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.WorkItem:HighCostItems", 1000), 1, "WorkItem:HighCostItems COS query count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.FeatureTask:ByMinStoryPoints", 5), 1, "FeatureTask:ByMinStoryPoints count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.BugReport:BySeverity", "Critical"), 1, "BugReport:BySeverity count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.TechDebtTask:HighImpact", 8), 1, "TechDebtTask:HighImpact count")
    Do $$$AssertEquals(..CountQueryRows("TaskTracker.Model.Comment:ByWorkItemCode", "FEAT-L6"), 1, "Comment:ByWorkItemCode count")

    // Простий вбудований SQL
    Set avgRate = ##class(TaskTracker.Model.Developer).GetAverageRateByRole("Backend Developer", .devCnt)
    Do $$$AssertEquals(devCnt, 2, "Embedded SQL COUNT for Backend Developer")
    Do $$$AssertEquals(avgRate, 200, "Embedded SQL AVG for Backend Developer")

    Do $$$AssertStatusOK(##class(TaskTracker.Model.Project).UpdateBudgetByKey("PRJL6", 30000), "Embedded SQL UPDATE Project budget")
    Set reopenedProj = ##class(TaskTracker.Model.Project).%OpenId("PRJL6")
    Do reopenedProj.%Reload()
    Do $$$AssertEquals(reopenedProj.AllocatedBudget, 30000, "Updated budget persisted")

    Do $$$AssertStatusOK(##class(TaskTracker.Model.Sprint).GetWorkloadSummary("PRJL6||1", .tCnt, .tHrs, .tCost), "Embedded SQL Sprint workload summary")
    Do $$$AssertEquals(tCnt, 3, "Sprint workload task count = 3")
    Do $$$AssertEquals(tHrs, 10, "Sprint workload total hours = 10")
    Do $$$AssertEquals(tCost, 2000, "Sprint workload total cost = 2000")

    // Курсорний вбудований SQL + ->
    Do $$$AssertEquals(##class(TaskTracker.Model.Project).PrintProjectTasks("PRJL6", 0), 3, "Cursor embedded SQL returns 3 tasks for PRJL6")

    // Динамічний SQL + ->
    Do $$$AssertEquals(##class(TaskTracker.Model.WorkItem).SearchDynamic("Todo", "PRJL6", 4, 0), 1, "Dynamic SQL filter matches FEAT-L6")

    // Тригер (INSERT + UPDATE + DELETE)
    Do ##class(TaskTracker.Model.WorkItem).ClearAuditLog()
    Set trgBug = ##class(TaskTracker.Model.BugReport).%New()
    Set trgBug.Code = "BUG-TRG-TEST"
    Set trgBug.Title = "Trigger test"
    Set trgBug.Status = "Todo"
    Set trgBug.Sprint = spr
    Set trgBug.Severity = "Major"
    Do $$$AssertStatusOK(trgBug.%Save(), "Trigger INSERT bug saved")

    Do $$$AssertStatusOK(##class(TaskTracker.Model.WorkItem).UpdateStatusByCode("BUG-TRG-TEST", "Done"), "Trigger UPDATE bug status")
    Do $$$AssertStatusOK(##class(TaskTracker.Model.WorkItem).%DeleteId(trgBug.%Id()), "Trigger DELETE bug")

    Do $$$AssertEquals($Get(^TaskTrackerAudit), 3, "Trigger logged 3 operations")
    Set e1 = ^TaskTrackerAudit(1)
    Set e2 = ^TaskTrackerAudit(2)
    Set e3 = ^TaskTrackerAudit(3)
    Do $$$AssertEquals($List(e1, 2)_":"_$List(e1, 4)_":"_$List(e1, 6), "INSERT:BUG-TRG-TEST:Todo", "Trigger INSERT logged")
    Do $$$AssertEquals($List(e2, 2)_":"_$List(e2, 5)_"->"_$List(e2, 6), "UPDATE:Todo->Done", "Trigger UPDATE old->new status logged")
    Do $$$AssertEquals($List(e3, 2)_":"_$List(e3, 4)_":"_$List(e3, 5), "DELETE:BUG-TRG-TEST:Done", "Trigger DELETE logged")
}

/// Допоміжний підрахунок рядків, повернутих класовим запитом.
Method CountQueryRows(classQuery As %String, args...) As %Integer
{
    Set rs = ##class(%Library.ResultSet).%New(classQuery)
    Set sc = rs.Execute(args...)
    If $$$ISERR(sc) {
        Return -1
    }
    Set cnt = 0
    While rs.Next() {
        Set cnt = cnt + 1
    }
    Do rs.Close()
    Return cnt
}

/// Точка запуску всіх тестів із термінала IRIS.
ClassMethod RunAll() As %Status
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }
    Set ^UnitTestRoot = "/opt/irisapp/src/TaskTracker"
    Return ##class(%UnitTest.Manager).RunTest("Tests:TaskTracker.Tests.ModelTests", "/noload/norecursive/nodelete")
}

}
