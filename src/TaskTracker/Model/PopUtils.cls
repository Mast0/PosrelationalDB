/// Допоміжні генератори тестових даних для %Library.Populate та пакетного заповнення моделі.
Class TaskTracker.Model.PopUtils
{

/// Унікальний корпоративний ідентифікатор розробника.
ClassMethod CorporateIdGen() As %String
{
    Return "DEV-"_$Increment(^TaskTrackerPopSeq("DEV"))
}

/// Унікальний ключ проєкту.
ClassMethod ProjectKeyGen() As %String
{
    Return "PRJ"_$Increment(^TaskTrackerPopSeq("PRJ"))
}

/// Унікальний код задачі.
ClassMethod WorkItemCodeGen() As %String
{
    Return "TASK-"_$Increment(^TaskTrackerPopSeq("TASK"))
}

/// Унікальний email розробника.
ClassMethod EmailGen() As %String
{
    Return "dev"_$Increment(^TaskTrackerPopSeq("EMAIL"))_"@kpi.ua"
}

/// Роль розробника зі списку домену.
ClassMethod RoleGen() As %String
{
    Set items = $ListBuild("Tech Lead", "Backend Developer", "QA Engineer", "DevOps Engineer", "Database Architect")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Нікнейм у Telegram.
ClassMethod TelegramGen() As %String
{
    Return "@dev_user_"_$Increment(^TaskTrackerPopSeq("TG"))
}

/// Назва навички для ключа масиву SkillLevels.
ClassMethod SkillKeyGen() As %String
{
    Set items = $ListBuild("ObjectScript", "SQL", "REST", "Docker", "UnitTest", "Git", "IRIS")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Рівень володіння навичкою (1..10).
ClassMethod SkillLevelGen() As %Integer
{
    Return $Random(10) + 1
}

/// Тег задачі.
ClassMethod TagGen() As %String
{
    Set items = $ListBuild("backend", "sql", "api", "refactor", "hotfix", "export", "security")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Критерій приймання фічі.
ClassMethod CriteriaGen() As %String
{
    Set items = $ListBuild("Покриття unit-тестами >= 80%", "Час відповіді < 200 мс", "Валідація обов'язкових полів", "Коректна робота з UTF-8")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Крок відтворення дефекту.
ClassMethod StepGen() As %String
{
    Set items = $ListBuild("Авторизуватися в системі", "Відкрити картку задачі", "Передати порожній список параметрів", "Перевірити журнал помилок")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Уражений файл для задачі технічного боргу.
ClassMethod FileGen() As %String
{
    Set items = $ListBuild("WorkItem.cls", "Sprint.cls", "Project.cls", "Demo.cls", "Store.cls", "Traversal.cls")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Версія застосунку для BugReport.
ClassMethod VersionGen() As %String
{
    Set items = $ListBuild("v1.0.0", "v1.2.1", "v1.4.2", "v2.0.0", "v2.1.0-rc1")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Назва модуля для TechDebtTask.
ClassMethod ModuleGen() As %String
{
    Set items = $ListBuild("Core", "Persistence", "Notifications", "Reporting", "Authentication", "Search")
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Текст технічної специфікації для %Stream.GlobalCharacter.
ClassMethod SpecTextGen() As %String
{
    Set items = $ListBuild(
        "Автоматично згенерована специфікація задачі з перевіркою обмежень моделі.",
        "Опис вимог до збереження об'єктів, індексів та каскадних зв'язків у БД IRIS.",
        "Деталі інтеграції бізнес-логіки та модульного тестування компонента."
    )
    Return $List(items, $Random($ListLength(items)) + 1)
}

/// Набір байтів для %Stream.GlobalBinary.
ClassMethod BinaryPayloadGen() As %String
{
    Return $Char(37,80,68,70,45,49,46,55)_"-"_($Random(9000)+1000)
}

/// Повертає випадковий наявний ID із зазначеної SQL-таблиці.
ClassMethod RandomId(sqlTable As %String) As %String
{
    Set ids = ""
    Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT ID FROM "_sqlTable)
    While rs.%Next() {
        Set ids = ids_$ListBuild(rs.%GetData(1))
    }
    Set cnt = $ListLength(ids)
    If cnt = 0 {
        Return ""
    }
    Return $List(ids, $Random(cnt) + 1)
}

ClassMethod RandomDeveloperId() As %String [ CodeMode = expression ]
{
..RandomId("TaskTracker_Model.Developer")
}

ClassMethod RandomProjectId() As %String [ CodeMode = expression ]
{
..RandomId("TaskTracker_Model.Project")
}

ClassMethod RandomSprintId() As %String [ CodeMode = expression ]
{
..RandomId("TaskTracker_Model.Sprint")
}

ClassMethod RandomWorkItemId() As %String [ CodeMode = expression ]
{
..RandomId("TaskTracker_Model.WorkItem")
}

/// Пакетна генерація тестових даних для всіх класів моделі в порядку залежностей.
ClassMethod PopulateAll(count As %Integer = 5, verbose As %Boolean = 1) As %Status
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    If count < 1 {
        Set count = 1
    }

    Set devCnt = ##class(TaskTracker.Model.Developer).Populate(count, 0)
    Set projCnt = ##class(TaskTracker.Model.Project).Populate(count, 0)
    Set sprCnt = ##class(TaskTracker.Model.Sprint).Populate(count, 0)
    Set featCnt = ##class(TaskTracker.Model.FeatureTask).Populate(count, 0)
    Set bugCnt = ##class(TaskTracker.Model.BugReport).Populate(count, 0)
    Set debtCnt = ##class(TaskTracker.Model.TechDebtTask).Populate(count, 0)
    Set commCnt = ##class(TaskTracker.Model.Comment).Populate(count, 0)

    If verbose {
        Write !,"--- Автогенерація завершена ---",!
        Write "Створено: Developer=",devCnt,", Project=",projCnt,", Sprint=",sprCnt
        Write ", FeatureTask=",featCnt,", BugReport=",bugCnt,", TechDebtTask=",debtCnt,", Comment=",commCnt,!

        Write !,"Приклади згенерованих записів:",!
        Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 5 ID, CorporateId, FullName, ""Role"", HourlyRate FROM TaskTracker_Model.Developer ORDER BY ID DESC")
        While rs.%Next() {
            Write "  [Developer #",rs.%GetData(1),"] ",rs.%GetData(2)," — ",rs.%GetData(3)," (",rs.%GetData(4),", ",rs.%GetData(5)," грн/год)",!
        }

        Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 5 ID, Key, Name, AllocatedBudget FROM TaskTracker_Model.Project ORDER BY ID DESC")
        While rs.%Next() {
            Write "  [Project #",rs.%GetData(1),"] ",rs.%GetData(2)," — ",rs.%GetData(3)," (бюджет: ",rs.%GetData(4),")",!
        }

        Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 5 ID, Project->Key, Number, DurationDays FROM TaskTracker_Model.Sprint ORDER BY ID DESC")
        While rs.%Next() {
            Write "  [Sprint ",rs.%GetData(1),"] ",rs.%GetData(2)," #",rs.%GetData(3)," (",rs.%GetData(4)," дн.)",!
        }

        Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT TOP 5 ID, Code, Title, Status, EstimatedCost FROM TaskTracker_Model.WorkItem ORDER BY ID DESC")
        While rs.%Next() {
            Write "  [WorkItem #",rs.%GetData(1),"] ",rs.%GetData(2),": ",rs.%GetData(3)," | ",rs.%GetData(4)," | вартість=",rs.%GetData(5),!
        }
    }
    Return $$$OK
}

}
