/// Запис проєктів, спринтів і задач у глобал ^TaskTracker.
Class TaskTracker.Globals.Store
{

/// Збереження проєкту як рядкового списку з роздільником "^".
ClassMethod AddProject()
{
    Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту (напр. TRACK): "), "U")
    Set pName = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Назва проєкту: ")
    Set teamLead = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Тімлід: ")
    Set budget = ##class(TaskTracker.Globals.Input).ReadPositiveNum("Бюджет проєкту (грн): ")

    Set cleanName = $Translate(pName, "^", "-")
    Set cleanLead = $Translate(teamLead, "^", "-")
    Set nodeVal = cleanName_"^"_cleanLead_"^"_budget
    Set ^TaskTracker(pKey) = nodeVal

    Write "Проєкт збережено у ^TaskTracker(""",pKey,"""). Полів у рядковому списку: ",$Length(nodeVal, "^"),!
    Quit
}

/// Збереження спринту як вкладеного рядкового списку (роздільники "^" та "/").
ClassMethod AddSprint()
{
    Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
    If '$Data(^TaskTracker(pKey)) {
        Write "Проєкт '",pKey,"' не знайдено. Спочатку створіть проєкт (пункт 1).",!
        Quit
    }

    Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту (ціле число > 0): ")
    Set goal = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Мета спринту: ")
    Set scrumMaster = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Скрам-майстер: ")
    Set startH = ##class(TaskTracker.Globals.Input).ReadDate("Дата початку (YYYY-MM-DD): ")
    For {
        Set endH = ##class(TaskTracker.Globals.Input).ReadDate("Дата завершення (YYYY-MM-DD): ")
        Quit:(endH >= startH)
        Write "Дата завершення не може бути ранішою за дату початку.",!
    }
    Set capacity = ##class(TaskTracker.Globals.Input).ReadPositiveNum("Ємність спринту (год): ")

    Set startStr = $ZDate(startH, 3)
    Set endStr = $ZDate(endH, 3)
    Set cleanGoal = $Translate(goal, "^/", "--")
    Set cleanSM = $Translate(scrumMaster, "^/", "--")
    Set nodeVal = cleanGoal_"^"_cleanSM_"^"_startStr_"/"_endStr_"^"_capacity
    Set ^TaskTracker(pKey, sNum) = nodeVal

    Write "Спринт #",sNum," збережено. Період (вкладений $Piece): ",$Piece($Piece(nodeVal, "^", 3), "/", 1)," .. ",$Piece($Piece(nodeVal, "^", 3), "/", 2),!
    Quit
}

/// Збереження задачі з датою ($HOROLOG) та списком ($ListBuild) в індексах і системним списком у значенні.
ClassMethod AddTask()
{
    Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
    If '$Data(^TaskTracker(pKey)) {
        Write "Проєкт '",pKey,"' не знайдено.",!
        Quit
    }

    Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
    If '$Data(^TaskTracker(pKey, sNum)) {
        Write "Спринт #",sNum," у проєкті '",pKey,"' не знайдено.",!
        Quit
    }

    Set workDate = ##class(TaskTracker.Globals.Input).ReadDate("Планова дата виконання (YYYY-MM-DD): ")
    Set tType = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Тип задачі (FEATURE / BUG / TECH-DEBT): "), "U")
    Set tCode = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Код задачі (напр. TRACK-101): "), "U")
    Set taskKey = $ListBuild(tType, tCode)

    Set title = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Назва задачі: ")
    Set status = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Статус (Todo / InProgress / InReview / Done / Blocked): ")
    Set priority = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Пріоритет (Low / Medium / High / Critical): ")
    Set assignee = ##class(TaskTracker.Globals.Input).ReadNonEmpty("Виконавець: ")
    Set estHours = ##class(TaskTracker.Globals.Input).ReadPositiveNum("Оцінка часу (год): ")
    Set rawTags = ##class(TaskTracker.Globals.Input).ReadOptional("Теги через кому (напр. export, pdf, sprint): ")

    Set cleanTags = ..NormalizeTags(rawTags)
    If cleanTags '= "" {
        Set tagsList = $ListFromString(cleanTags, ",")
    } Else {
        Set tagsList = ""
    }

    Set taskVal = $ListBuild(title, status, priority, assignee, estHours, tagsList)
    Set ^TaskTracker(pKey, sNum, workDate, taskKey) = taskVal

    Write "Задачу збережено: ",$ListToString(taskKey, ":", 1)," на дату ",$ZDate(workDate, 3),!
    Write "Перевірка системного списку: $ListValid=",$ListValid(taskVal),", елементів=",$ListLength(taskVal),!
    Quit
}

/// Нормалізація рядка тегів перед перетворенням у системний список.
ClassMethod NormalizeTags(rawCsv As %String) As %String
{
    Set result = ""
    Set count = $Length(rawCsv, ",")
    For i=1:1:count {
        Set tag = $ZConvert($ZStrip($Piece(rawCsv, ",", i), "<>W"), "L")
        Set tag = $Translate(tag, " ", "-")
        If tag '= "" {
            Set result = $Select(result="":tag, 1:result_","_tag)
        }
    }
    Return result
}

}
