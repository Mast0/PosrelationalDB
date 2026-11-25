/// Точка входу та головне меню роботи з глобалом ^TaskTracker(projectKey, sprintNum, workDate, taskKey).
Class TaskTracker.Globals.App
{

/// Запуск інтерактивного меню трекера задач.
ClassMethod Main()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    For {
        Write !,"--- Трекер задач: робота з глобалами та списками IRIS ---",!
        Write "1. Додати проєкт (рядковий список)",!
        Write "2. Додати спринт до проєкту (вкладений рядковий список)",!
        Write "3. Додати задачу до спринту (системний список)",!
        Write "4. Переглянути дані через $Order",!
        Write "5. Обхід дерева через $Query / $QLength / $QSubscript",!
        Write "6. Перевірити вузол через $Data та $Get",!
        Write "7. Пошук і порівняння тегів ($ListFind / $ListSame / $ListLength)",!
        Write "8. Архівувати гілку спринту (Merge)",!
        Write "9. Видалити дані (Kill / ZKill)",!
        Write "0. Вихід",!
        Write "Оберіть дію: "
        Read choice
        Write !
        Set choice = $ZStrip(choice, "<>W")

        If choice = "1" {
            Do ##class(TaskTracker.Globals.Store).AddProject()
        } ElseIf choice = "2" {
            Do ##class(TaskTracker.Globals.Store).AddSprint()
        } ElseIf choice = "3" {
            Do ##class(TaskTracker.Globals.Store).AddTask()
        } ElseIf choice = "4" {
            Do ##class(TaskTracker.Globals.Traversal).BrowseWithOrder()
        } ElseIf choice = "5" {
            Do ##class(TaskTracker.Globals.Traversal).TraverseWithQuery()
        } ElseIf choice = "6" {
            Do ##class(TaskTracker.Globals.Inspect).CheckNode()
        } ElseIf choice = "7" {
            Do ##class(TaskTracker.Globals.Inspect).SearchAndCompareTags()
        } ElseIf choice = "8" {
            Do ##class(TaskTracker.Globals.Manage).ArchiveSprint()
        } ElseIf choice = "9" {
            Do ##class(TaskTracker.Globals.Manage).DeleteData()
        } ElseIf choice = "0" {
            Write "Роботу завершено.",!
            Quit
        } Else {
            Write "Невірний пункт меню. Спробуйте ще раз.",!
        }
    }
    Quit
}

}
