/// Архівування гілок (Merge) та видалення даних (Kill / ZKill) у глобалі ^TaskTracker.
Class TaskTracker.Globals.Manage
{

/// Копіювання гілки спринту в архівний глобал командою Merge.
ClassMethod ArchiveSprint()
{
    Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
    Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту для архівування: ")

    If '$Data(^TaskTracker(pKey, sNum)) {
        Write "Гілку спринту не знайдено.",!
        Quit
    }

    Set archiveTag = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Мітка архіву (напр. Q4-2026): "), "U")
    Merge ^TaskTrackerArchive(archiveTag, pKey, sNum) = ^TaskTracker(pKey, sNum)

    Write "Виконано Merge у ^TaskTrackerArchive(""",archiveTag,""", """,pKey,""", ",sNum,"). Вміст архіву:",!
    Do ##class(TaskTracker.Globals.Traversal).PrintArchiveBranch(archiveTag)
    Quit
}

/// Операції видалення через Kill та ZKill із демонстрацією стану $Data.
ClassMethod DeleteData()
{
    Write "1 - Видалити одну задачу (Kill)",!
    Write "2 - Видалити лише метадані спринту зі збереженням задач (ZKill)",!
    Write "3 - Видалити всю гілку спринту (Kill)",!
    Write "4 - Повністю очистити ^TaskTracker та ^TaskTrackerArchive (Kill)",!
    Write "0 - Назад",!
    Write "Оберіть дію: "
    Read subChoice
    Write !
    Set subChoice = $ZStrip(subChoice, "<>W")

    If subChoice = "1" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set wDate = ##class(TaskTracker.Globals.Input).ReadDate("Дата (YYYY-MM-DD): ")
        Set tType = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Тип задачі: "), "U")
        Set tCode = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Код задачі: "), "U")
        Set tKey = $ListBuild(tType, tCode)

        If '$Data(^TaskTracker(pKey, sNum, wDate, tKey)) {
            Write "Задачу не знайдено.",!
            Quit
        }
        Kill ^TaskTracker(pKey, sNum, wDate, tKey)
        Write "Задачу видалено. Поточний $Data = ",$Data(^TaskTracker(pKey, sNum, wDate, tKey)),!
    } ElseIf subChoice = "2" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        Set dBefore = $Data(^TaskTracker(pKey, sNum))
        If dBefore = 0 {
            Write "Спринт не знайдено.",!
            Quit
        }
        Write "$Data до ZKill = ",dBefore," (",##class(TaskTracker.Globals.Inspect).FormatDataState(dBefore),")",!
        ZKill ^TaskTracker(pKey, sNum)
        Set dAfter = $Data(^TaskTracker(pKey, sNum))
        Write "$Data після ZKill = ",dAfter," (",##class(TaskTracker.Globals.Inspect).FormatDataState(dAfter),")",!
    } ElseIf subChoice = "3" {
        Set pKey = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Ключ проєкту: "), "U")
        Set sNum = ##class(TaskTracker.Globals.Input).ReadPositiveInt("Номер спринту: ")
        If '$Data(^TaskTracker(pKey, sNum)) {
            Write "Спринт не знайдено.",!
            Quit
        }
        Set confirm = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Видалити всю гілку спринту? (y/n): "), "L")
        If (confirm = "y") || (confirm = "yes") || (confirm = "так") {
            Kill ^TaskTracker(pKey, sNum)
            Write "Гілку спринту видалено.",!
        } Else {
            Write "Видалення скасовано.",!
        }
    } ElseIf subChoice = "4" {
        Set confirm = $ZConvert(##class(TaskTracker.Globals.Input).ReadNonEmpty("Очистити всі дані ^TaskTracker і ^TaskTrackerArchive? (y/n): "), "L")
        If (confirm = "y") || (confirm = "yes") || (confirm = "так") {
            Kill ^TaskTracker, ^TaskTrackerArchive
            Write "Глобали очищено.",!
        } Else {
            Write "Очищення скасовано.",!
        }
    }
    Quit
}

}
