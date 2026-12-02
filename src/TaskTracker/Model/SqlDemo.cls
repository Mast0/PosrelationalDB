/// Демонстрація запитів, вбудованого та динамічного SQL, неявних з'єднань, тригера та IdKey (КП №6).
Class TaskTracker.Model.SqlDemo
{

/// Допоміжний вивід результатів класового запиту через %Library.ResultSet.
ClassMethod RunQuery(classQuery As %String, args...) As %Integer
{
    Set rs = ##class(%Library.ResultSet).%New(classQuery)
    Set sc = rs.Execute(args...)
    If $$$ISERR(sc) {
        Do $System.Status.DisplayError(sc)
        Return 0
    }
    Set colCount = rs.GetColumnCount()
    Set rowCount = 0
    While rs.Next() {
        Set rowCount = rowCount + 1
        Set line = ""
        For col=1:1:colCount {
            Set colName = rs.GetColumnName(col)
            Set val = rs.GetData(col)
            Set line = line_$Select(col>1:" | ",1:"")_colName_"="_val
        }
        Write "  ",line,!
    }
    Do rs.Close()
    Return rowCount
}

/// Повний сценарій: IdKey у глобалах, запити в усіх класах, COS-запит, SQL-методи, тригер.
ClassMethod Run()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    Do ##class(TaskTracker.Model.WorkItem).ClearAuditLog()
    Do ##class(TaskTracker.Model.Demo).Run()

    Write !,"1. Глобали після заміни Unique на IdKey",!
    Write "Developer (ключ підпису CorporateId):",!
    ZWrite ^TaskTracker.Model.DeveloperD
    Write !,"Project і дочірній Sprint (ключ підпису Key):",!
    ZWrite ^TaskTracker.Model.ProjectD
    Write !,"WorkItem (звичайний числовий ID):",!
    ZWrite ^TaskTracker.Model.WorkItemD

    Write !,"2. Запити (%SQLQuery та %Query) для всіх класів",!
    Write !,"[ContactInfo:Directory] Контакти розробників:",!
    Do ..RunQuery("TaskTracker.Model.ContactInfo:Directory")

    Write !,"[Developer:ByRole('role1')] Розробники з роллю 'role1':",!
    Do ..RunQuery("TaskTracker.Model.Developer:ByRole", "role1")

    Write !,"[Project:ByMinBudget(15000)] Проєкти з бюджетом >= 15000 (-> TeamLead):",!
    Do ..RunQuery("TaskTracker.Model.Project:ByMinBudget", 15000)

    Write !,"[Sprint:ByProjectKey('PROJ1')] Спринти проєкту PROJ1 (-> Project, ScrumMaster):",!
    Do ..RunQuery("TaskTracker.Model.Sprint:ByProjectKey", "PROJ1")

    Write !,"[WorkItem:ByStatus('Todo')] Задачі зі статусом Todo (-> Assignee, Sprint->Project):",!
    Do ..RunQuery("TaskTracker.Model.WorkItem:ByStatus", "Todo")

    Write !,"[WorkItem:HighCostItems(600)] COS-запит (%Query) задач з вартістю >= 600:",!
    Do ..RunQuery("TaskTracker.Model.WorkItem:HighCostItems", 600)

    Write !,"[FeatureTask:ByMinStoryPoints(4)] Фічі з StoryPoints >= 4:",!
    Do ..RunQuery("TaskTracker.Model.FeatureTask:ByMinStoryPoints", 4)

    Write !,"[BugReport:BySeverity('Critical')] Критичні дефекти:",!
    Do ..RunQuery("TaskTracker.Model.BugReport:BySeverity", "Critical")

    Write !,"[TechDebtTask:HighImpact(8)] Технічний борг з виграшем >= 8:",!
    Do ..RunQuery("TaskTracker.Model.TechDebtTask:HighImpact", 8)

    Write !,"[Comment:ByWorkItemCode('FEAT-1')] Коментарі до задачі FEAT-1 (-> WorkItem, Author):",!
    Do ..RunQuery("TaskTracker.Model.Comment:ByWorkItemCode", "FEAT-1")

    Write !,"3. Простий вбудований SQL у методах",!
    Set avgRate = ##class(TaskTracker.Model.Developer).GetAverageRateByRole("role1", .devCnt)
    Write "  Середня ставка для 'role1': ",avgRate," (кількість: ",devCnt,")",!

    Set sc = ##class(TaskTracker.Model.Sprint).GetWorkloadSummary("PROJ1||1", .tCnt, .tHrs, .tCost)
    If $$$ISOK(sc) {
        Write "  Спринт PROJ1||1: задач=",tCnt,", годин=",tHrs,", сумарна вартість=",tCost,!
    }

    Set sc = ##class(TaskTracker.Model.Project).UpdateBudgetByKey("PROJ1", 15000)
    If $$$ISOK(sc) {
        Set p1 = ##class(TaskTracker.Model.Project).%OpenId("PROJ1")
        Write "  Оновлений бюджет проєкту PROJ1: ",p1.AllocatedBudget,!
    }

    Write !,"4. Курсорний вбудований SQL та неявне з'єднання (->)",!
    Write "  Задачі проєкту PROJ1:",!
    Do ##class(TaskTracker.Model.Project).PrintProjectTasks("PROJ1", 1)

    Write !,"5. Динамічний SQL (%SQL.Statement) та неявне з'єднання (->)",!
    Write "  Фільтр (status='Todo', projectKey='PROJ1', minHours=4):",!
    Do ##class(TaskTracker.Model.WorkItem).SearchDynamic("Todo", "PROJ1", 4, 1)
    Write "  Фільтр (minHours=5):",!
    Do ##class(TaskTracker.Model.WorkItem).SearchDynamic("", "", 5, 1)

    Write !,"6. Демонстрація тригера AuditWorkItemChanges",!
    Set tmpBug = ##class(TaskTracker.Model.BugReport).%New()
    Set tmpBug.Code = "BUG-TRG"
    Set tmpBug.Title = "Trigger demonstration bug"
    Set tmpBug.Status = "Todo"
    Set tmpBug.Priority = "High"
    Set tmpBug.BaseHours = 2
    Set tmpBug.Severity = "Major"
    Do tmpBug.AssigneeSetObjectId("DEV-1")
    Do tmpBug.SprintSetObjectId("PROJ1||1")
    Do ##class(TaskTracker.Model.Demo).CheckStatus(tmpBug.%Save(), "INSERT BUG-TRG")

    Do ##class(TaskTracker.Model.Demo).CheckStatus(##class(TaskTracker.Model.WorkItem).UpdateStatusByCode("BUG-TRG", "InProgress"), "UPDATE BUG-TRG -> InProgress")
    Do ##class(TaskTracker.Model.Demo).CheckStatus(##class(TaskTracker.Model.WorkItem).%DeleteId(tmpBug.%Id()), "DELETE BUG-TRG")

    Write !,"Журнал аудиту тригера (^TaskTrackerAudit):",!
    Do ##class(TaskTracker.Model.WorkItem).PrintAuditLog()
    Quit
}

}
