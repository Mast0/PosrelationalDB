/// Демонстрація створення, заповнення всіх властивостей, збереження та читання об'єктів моделі TaskTracker.
Class TaskTracker.Model.Demo
{

/// Очищення екстентів у порядку залежностей.
ClassMethod ClearAll()
{
    Do ##class(TaskTracker.Model.Comment).%KillExtent()
    Do ##class(TaskTracker.Model.WorkItem).%KillExtent()
    Do ##class(TaskTracker.Model.Sprint).%KillExtent()
    Do ##class(TaskTracker.Model.Project).%KillExtent()
    Do ##class(TaskTracker.Model.Developer).%KillExtent()
    Quit
}

/// Створення по 2 об'єкти кожного класу, заповнення всіх властивостей і збереження в БД.
ClassMethod Run()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    Do ..ClearAll()
    Write "--- КП №4: створення та збереження об'єктів у БД IRIS ---",!

    // 1. Developer (2 об'єкти) + вбудовані ContactInfo (2 об'єкти) + масив SkillLevels
    Set dev1 = ##class(TaskTracker.Model.Developer).%New()
    Set dev1.CorporateId = "DEV-1"
    Set dev1.FullName = "test1"
    Set dev1.Role = "role1"
    Set dev1.HourlyRate = 100
    Set dev1.YearsOfExperience = 3
    // Спосіб 1 заповнення %SerialObject: через %New()
    Set contacts1 = ##class(TaskTracker.Model.ContactInfo).%New()
    Set contacts1.Email = "test1@example.com"
    Set contacts1.Phone = "+380000000001"
    Set contacts1.Telegram = "@test1"
    Set dev1.Contacts = contacts1
    Do dev1.SkillLevels.SetAt(8, "skill1")
    Do dev1.SkillLevels.SetAt(9, "skill2")
    Do ..CheckStatus(dev1.%Save(), "Developer #1")

    Set dev2 = ##class(TaskTracker.Model.Developer).%New()
    Set dev2.CorporateId = "DEV-2"
    Set dev2.FullName = "test2"
    Set dev2.Role = "role2"
    Set dev2.HourlyRate = 200
    Set dev2.YearsOfExperience = 5
    // Спосіб 2 заповнення %SerialObject: каскадний точковий синтаксис
    Set dev2.Contacts.Email = "test2@example.com"
    Set dev2.Contacts.Phone = "+380000000002"
    Set dev2.Contacts.Telegram = "@test2"
    Do dev2.SkillLevels.SetAt(7, "skill1")
    Do dev2.SkillLevels.SetAt(10, "skill3")
    Do ..CheckStatus(dev2.%Save(), "Developer #2")

    // 2. Project (2 об'єкти) — посилання (oref та SetObjectId) + список Team
    Set proj1 = ##class(TaskTracker.Model.Project).%New()
    Set proj1.Key = "PROJ1"
    Set proj1.Name = "test1"
    Set proj1.AllocatedBudget = 10000
    Set proj1.TeamLead = dev1
    Do proj1.Team.Insert(dev1)
    Do proj1.Team.Insert(dev2)
    Do ..CheckStatus(proj1.%Save(), "Project #1")

    Set proj2 = ##class(TaskTracker.Model.Project).%New()
    Set proj2.Key = "PROJ2"
    Set proj2.Name = "test2"
    Set proj2.AllocatedBudget = 20000
    Do proj2.TeamLeadSetObjectId(dev2.%Id())
    Do proj2.Team.Insert(dev2)
    Do ..CheckStatus(proj2.%Save(), "Project #2")

    // 3. Sprint (2 об'єкти) — відношення parent-children до Project
    Set spr1 = ##class(TaskTracker.Model.Sprint).%New()
    Set spr1.Number = 1
    Set spr1.Goal = "test1"
    Set spr1.StartDate = $ZDateH("2026-11-01", 3)
    Set spr1.EndDate = $ZDateH("2026-11-15", 3)
    Set spr1.CapacityHours = 40
    Set spr1.ScrumMaster = dev1
    Set spr1.Project = proj1
    Do ..CheckStatus(spr1.%Save(), "Sprint #1")

    Set spr2 = ##class(TaskTracker.Model.Sprint).%New()
    Set spr2.Number = 2
    Set spr2.Goal = "test2"
    Set spr2.StartDate = $ZDateH("2026-11-16", 3)
    Set spr2.EndDate = $ZDateH("2026-11-30", 3)
    Set spr2.CapacityHours = 50
    Do spr2.ScrumMasterSetObjectId(dev2.%Id())
    Set spr2.Project = proj2
    Do ..CheckStatus(spr2.%Save(), "Sprint #2")

    // 4. FeatureTask (2 об'єкти)
    Set feat1 = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat1.Code = "FEAT-1"
    Set feat1.Title = "test1"
    Set feat1.Status = "Todo"
    Set feat1.Priority = "Medium"
    Set feat1.BaseHours = 5
    Set feat1.CreatedAt = $ZDateH("2026-11-02", 3)
    Do feat1.Tags.Insert("tag1")
    Do feat1.Tags.Insert("tag2")
    Do feat1.DetailedSpec.WriteLine("spec text test1")
    Do feat1.Attachment.Write($Char(65,66,67,49))
    Set feat1.Assignee = dev1
    Set feat1.Sprint = spr1
    Set feat1.StoryPoints = 3
    Set feat1.IsCustomerFacing = 1
    Do feat1.AcceptanceCriteria.Insert("criteria1")
    Do ..CheckStatus(feat1.%Save(), "FeatureTask #1")

    Set feat2 = ##class(TaskTracker.Model.FeatureTask).%New()
    Set feat2.Code = "FEAT-2"
    Set feat2.Title = "test2"
    Set feat2.Status = "Done"
    Set feat2.Priority = "High"
    Set feat2.BaseHours = 8
    Set feat2.CreatedAt = $ZDateH("2026-11-17", 3)
    Do feat2.Tags.Insert("tag2")
    Do feat2.Tags.Insert("tag3")
    Do feat2.DetailedSpec.WriteLine("spec text test2")
    Do feat2.Attachment.Write($Char(65,66,67,50))
    Do feat2.AssigneeSetObjectId(dev2.%Id())
    Set feat2.Sprint = spr2
    Set feat2.StoryPoints = 5
    Set feat2.IsCustomerFacing = 0
    Do feat2.AcceptanceCriteria.Insert("criteria2")
    Do ..CheckStatus(feat2.%Save(), "FeatureTask #2")

    // 5. BugReport (2 об'єкти)
    Set bug1 = ##class(TaskTracker.Model.BugReport).%New()
    Set bug1.Code = "BUG-1"
    Set bug1.Title = "test1"
    Set bug1.Status = "InProgress"
    Set bug1.Priority = "High"
    Set bug1.BaseHours = 3
    Set bug1.CreatedAt = $ZDateH("2026-11-03", 3)
    Do bug1.Tags.Insert("bug1")
    Do bug1.DetailedSpec.WriteLine("bug spec test1")
    Do bug1.Attachment.Write($Char(66,85,71,49))
    Set bug1.Assignee = dev1
    Set bug1.Sprint = spr1
    Set bug1.Severity = "Major"
    Set bug1.AffectedVersion = "v1.0"
    Set bug1.RootCause = "cause1"
    Do bug1.ReproductionSteps.Insert("step1")
    Do ..CheckStatus(bug1.%Save(), "BugReport #1")

    Set bug2 = ##class(TaskTracker.Model.BugReport).%New()
    Set bug2.Code = "BUG-2"
    Set bug2.Title = "test2"
    Set bug2.Status = "Done"
    Set bug2.Priority = "Critical"
    Set bug2.BaseHours = 4
    Set bug2.CreatedAt = $ZDateH("2026-11-18", 3)
    Do bug2.Tags.Insert("bug2")
    Do bug2.DetailedSpec.WriteLine("bug spec test2")
    Do bug2.Attachment.Write($Char(66,85,71,50))
    Set bug2.Assignee = dev2
    Set bug2.Sprint = spr2
    Set bug2.Severity = "Critical"
    Set bug2.AffectedVersion = "v2.0"
    Set bug2.RootCause = "cause2"
    Do bug2.ReproductionSteps.Insert("step2")
    Do ..CheckStatus(bug2.%Save(), "BugReport #2")

    // 6. TechDebtTask (2 об'єкти)
    Set debt1 = ##class(TaskTracker.Model.TechDebtTask).%New()
    Set debt1.Code = "DEBT-1"
    Set debt1.Title = "test1"
    Set debt1.Status = "Todo"
    Set debt1.Priority = "Low"
    Set debt1.BaseHours = 6
    Set debt1.CreatedAt = $ZDateH("2026-11-04", 3)
    Do debt1.Tags.Insert("debt1")
    Do debt1.DetailedSpec.WriteLine("debt spec test1")
    Do debt1.Attachment.Write($Char(68,69,66,84,49))
    Set debt1.Assignee = dev1
    Set debt1.Sprint = spr1
    Set debt1.AffectedModule = "module1"
    Set debt1.MaintainabilityGain = 7
    Do debt1.ImpactedFiles.Insert("file1.cls")
    Do ..CheckStatus(debt1.%Save(), "TechDebtTask #1")

    Set debt2 = ##class(TaskTracker.Model.TechDebtTask).%New()
    Set debt2.Code = "DEBT-2"
    Set debt2.Title = "test2"
    Set debt2.Status = "InReview"
    Set debt2.Priority = "Medium"
    Set debt2.BaseHours = 7
    Set debt2.CreatedAt = $ZDateH("2026-11-19", 3)
    Do debt2.Tags.Insert("debt2")
    Do debt2.DetailedSpec.WriteLine("debt spec test2")
    Do debt2.Attachment.Write($Char(68,69,66,84,50))
    Set debt2.Assignee = dev2
    Set debt2.Sprint = spr2
    Set debt2.AffectedModule = "module2"
    Set debt2.MaintainabilityGain = 9
    Do debt2.ImpactedFiles.Insert("file2.cls")
    Do ..CheckStatus(debt2.%Save(), "TechDebtTask #2")

    // 7. Comment (2 об'єкти) — відношення parent-children до WorkItem
    Set c1 = ##class(TaskTracker.Model.Comment).%New()
    Set c1.Text = "test1"
    Set c1.CreatedAt = $ZDateTime($Horolog, 3)
    Set c1.IsInternal = 0
    Set c1.Author = dev1
    Set c1.WorkItem = feat1
    Do ..CheckStatus(c1.%Save(), "Comment #1")

    Set c2 = ##class(TaskTracker.Model.Comment).%New()
    Set c2.Text = "test2"
    Set c2.CreatedAt = $ZDateTime($Horolog, 3)
    Set c2.IsInternal = 1
    Set c2.Author = dev2
    Set c2.WorkItem = bug2
    Do ..CheckStatus(c2.%Save(), "Comment #2")

    // Перевірка читання збережених об'єктів із БД
    Set devIds = $ListBuild(dev1.%Id(), dev2.%Id())
    Set projIds = $ListBuild(proj1.%Id(), proj2.%Id())
    Set sprintIds = $ListBuild(spr1.%Id(), spr2.%Id())
    Set taskIds = $ListBuild(feat1.%Id(), feat2.%Id(), bug1.%Id(), bug2.%Id(), debt1.%Id(), debt2.%Id())
    Do ..VerifyFromDb(devIds, projIds, sprintIds, taskIds)
    Quit
}

/// Відкриття збережених об'єктів через %OpenId() та вивід усіх типів властивостей.
ClassMethod VerifyFromDb(devIds As %List, projIds As %List, sprintIds As %List, taskIds As %List)
{
    Write !,"--- Читання об'єктів із БД IRIS (%OpenId) ---",!

    Write !,"Розробники (вбудований %SerialObject + масив):",!
    For i=1:1:$ListLength(devIds) {
        Set dev = ##class(TaskTracker.Model.Developer).%OpenId($List(devIds, i))
        Set skillsText = ""
        Set key = ""
        For {
            Set val = dev.SkillLevels.GetNext(.key)
            Quit:key=""
            Set skillsText = skillsText_$Select(skillsText'="":", ",1:"")_key_":"_val
        }
        Write "  [ID=",dev.%Id(),"] ",dev.CorporateId," | ",dev.FullName," (",dev.Role,") | ставка=",dev.HourlyRate," | Email=",dev.Contacts.Email," | Навички=[",skillsText,"]",!
    }

    Write !,"Проєкти (посилання + список об'єктів + parent-children спринти):",!
    For i=1:1:$ListLength(projIds) {
        Set proj = ##class(TaskTracker.Model.Project).%OpenId($List(projIds, i))
        Write "  [ID=",proj.%Id(),"] ",proj.Key," — ",proj.Name," | Бюджет: ",proj.AllocatedBudget," | Тімлід: ",proj.TeamLead.FullName," | Учасників у Team: ",proj.Team.Count()," | Спринтів: ",proj.Sprints.Count(),!
    }

    Write !,"Спринти (обчислювана властивість DurationDays + one-many задачі):",!
    For i=1:1:$ListLength(sprintIds) {
        Set spr = ##class(TaskTracker.Model.Sprint).%OpenId($List(sprintIds, i))
        Write "  [ID=",spr.%Id(),"] ",spr.Project.Key," #",spr.Number," (",spr.DurationDays," дн.) | Скрам-майстер: ",spr.ScrumMaster.FullName," | Задач: ",spr.Items.Count(),!
    }

    Write !,"Задачі (поліморфізм WorkItem, потоки, списки, обчислювана вартість, коментарі):",!
    For i=1:1:$ListLength(taskIds) {
        Set task = ##class(TaskTracker.Model.WorkItem).%OpenId($List(taskIds, i))
        If '$IsObject(task) {
            Write "  [Помилка] Задачу ID=",$List(taskIds, i)," не знайдено в БД.",!
            Continue
        }
        Set tagsText = ""
        For j=1:1:task.Tags.Count() {
            Set tagsText = tagsText_$Select(tagsText'="":", ",1:"")_task.Tags.GetAt(j)
        }
        Do task.DetailedSpec.Rewind()
        Set firstLine = task.DetailedSpec.ReadLine(, .sc)
        Write "  [ID=",task.%Id()," | ",$ClassName(task),"] ",task.Code,": ",task.Title,!
        Write "    Виконавець: ",task.Assignee.FullName," | Вартість: ",task.EstimatedCost," | Теги: [",tagsText,"]",!
        Write "    Потік DetailedSpec: ",firstLine," | Attachment (байтів): ",task.Attachment.Size," | Коментарів: ",task.Comments.Count(),!
        For k=1:1:task.Comments.Count() {
            Set cm = task.Comments.GetAt(k)
            Write "      Коментар (",cm.Author.FullName,"): ",cm.Text,!
        }
    }
    Quit
}

/// Перевірка статусу збереження об'єкта.
ClassMethod CheckStatus(sc As %Status, label As %String) As %Boolean
{
    If $$$ISERR(sc) {
        Write "Помилка [",label,"]: "
        Do $System.Status.DisplayError(sc)
        Return 0
    }
    Write "OK: ",label,!
    Return 1
}

}
