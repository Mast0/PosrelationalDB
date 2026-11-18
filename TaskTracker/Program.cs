using System.Text;
using TaskTracker.Enums;
using TaskTracker.Models;

namespace TaskTracker;

internal static class Program
{
    private static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;

        PrintHeader("ТРЕКЕР ПРОЄКТІВ ТА ЗАДАЧ");

        // Створення команди та демонстрація інкапсуляції
        PrintSection("1. Створення команди та демонстрація інкапсуляції");

        var leadDev = new Developer(
            id: 1,
            fullName: "Олександр Коваленко",
            email: "o.kovalenko@kpi.ua",
            role: "Tech Lead",
            yearsOfExperience: 7,
            hourlyRate: 1450m,
            skills: new[] { "C#", ".NET", "System Design", "SQL" });

        var backendDev = new Developer(
            id: 2,
            fullName: "Марія Шевченко",
            email: "m.shevchenko@kpi.ua",
            role: "Backend Developer",
            yearsOfExperience: 4,
            hourlyRate: 1100m,
            skills: new[] { "C#", "REST API", "PostgreSQL", "Docker" });

        var qaEngineer = new Developer(
            id: 3,
            fullName: "Дмитро Бондар",
            email: "d.bondar@kpi.ua",
            role: "QA Automation Engineer",
            yearsOfExperience: 3,
            hourlyRate: 850m,
            skills: new[] { "xUnit", "Playwright", "CI/CD" });

        // Зміна приватної ставки через публічний метод
        backendDev.UpdateHourlyRate(1200m);

        Console.WriteLine($"Представлення через ToString(): {leadDev}");
        Console.WriteLine($"Чи має {backendDev.FullName} навичку 'REST API'? {backendDev.HasSkill("REST API")}");
        Console.WriteLine($"Оцінка 10 год роботи {backendDev.FullName} за новою ставкою: {backendDev.CalculateWorkCost(10):F2} грн");
        Console.WriteLine();
        Console.WriteLine(leadDev.GetProfileSummary());
        Console.WriteLine(backendDev.GetProfileSummary());
        Console.WriteLine(qaEngineer.GetProfileSummary());

        // Створення проєкту та об'єктів усіх класів-нащадків WorkItem
        PrintSection("2. Створення проєкту та об'єктів усіх класів-нащадків");

        var project = new Project(
            key: "TRACK",
            name: "TaskFlow Platform",
            description: "Внутрішня система управління ІТ-проєктами, спринтами та якістю коду",
            allocatedBudget: 65000m,
            teamLead: leadDev);

        project.AddTeamMember(backendDev);
        project.AddTeamMember(qaEngineer);

        // FeatureTask - успадковує WorkItem
        var featureTask = new FeatureTask(
            code: "TRACK-101",
            title: "Експорт звітів спринту у PDF",
            description: "Додати генерацію аналітичного звіту спринту з графіком прогресу",
            priority: PriorityLevel.Medium,
            baseEstimatedHours: 12.0,
            reporter: leadDev,
            storyPoints: 5,
            isCustomerFacing: true,
            designDocUrl: "https://wiki.kpi-team.ua/docs/track-101");

        // BugReport - успадковує WorkItem
        var bugReport = new BugReport(
            code: "TRACK-102",
            title: "Помилка 500 при фільтрації задач без тегів",
            description: "Запит на пошук кидає NullReferenceException, якщо список тегів порожній",
            priority: PriorityLevel.Critical,
            baseEstimatedHours: 4.0,
            reporter: qaEngineer,
            severity: BugSeverity.Critical,
            affectedVersion: "v1.4.2");

        bugReport.AddReproductionStep("Авторизуватися під роллю Developer");
        bugReport.AddReproductionStep("Відкрити фільтр беклогу та залишити поле тегів порожнім");
        bugReport.AddReproductionStep("Натиснути кнопку 'Застосувати фільтр'");

        // TechDebtTask - успадковує WorkItem
        var techDebtTask = new TechDebtTask(
            code: "TRACK-103",
            title: "Декомпозиція сервісу сповіщень",
            description: "Відокремити Email- та Webhook-відправники у незалежні стратегії",
            priority: PriorityLevel.Medium,
            baseEstimatedHours: 8.0,
            reporter: backendDev,
            affectedModule: "Notifications",
            maintainabilityGainScore: 9,
            impactedFiles: new[]
            {
                "Services/NotificationService.cs",
                "Handlers/SprintEventHandler.cs",
                "Config/SmtpSettings.cs",
                "Tests/NotificationTests.cs"
            });

        Console.WriteLine("Створено об'єкти: Project, 3x Developer, FeatureTask, BugReport, TechDebtTask.");

        // Перевантажені методи
        PrintSection("3. Перевантажені методи");

        // Перевантаження AddTag на один тег та декілька тегів
        featureTask.AddTag("export");
        featureTask.AddTag("pdf-report", "analytics", "sprint");
        bugReport.AddTag("hotfix", "backend");
        techDebtTask.AddTag("refactoring", "backend");

        // Перевантаження AssignTo з коментарем та без
        featureTask.AssignTo(backendDev);
        bugReport.AssignTo(leadDev, "Критичний інцидент потребує втручання Tech Lead");
        techDebtTask.AssignTo(backendDev, "Автор має контекст модуля Notifications");

        // Перевантаження коментарів
        var explicitComment = new Comment(
            id: 1,
            author: qaEngineer,
            text: "Підтверджено на тестовому стенді v1.4.2.",
            isInternalNote: false);
        explicitComment.EditText("Підтверджено на тестовому стенді v1.4.2 та додано стек-трейс.");
        Console.WriteLine($"Форматований коментар: {explicitComment.FormatDisplay()}");

        bugReport.AddComment(explicitComment);
        featureTask.AddComment(leadDev, "Дизайн макетів погоджено із замовником.");
        techDebtTask.AddComment(backendDev, "Покрити рефакторинг інтеграційними тестами.", isInternalNote: true);

        // Перевантаження FeatureTask.AddAcceptanceCriterion
        featureTask.AddAcceptanceCriterion("PDF-файл містить таблицю задач та відсоток виконання");
        featureTask.AddAcceptanceCriterion("Генерація звіту триває не довше 2 секунд", isMandatory: true);

        // Перевантаження Project.AddWorkItem
        project.AddWorkItem(featureTask);
        project.AddWorkItem(new WorkItem[] { bugReport, techDebtTask });

        // Перевантаження Project.FindItems, пошук за статусом, за виконавцем, за тегом
        List<WorkItem> todoItems = project.FindItems(WorkItemStatus.Todo);
        List<WorkItem> backendItems = project.FindItems(backendDev);
        List<WorkItem> backendTaggedItems = project.FindItems("backend");

        Console.WriteLine($"Пошук за статусом Todo: знайдено {todoItems.Count} задач(і).");
        Console.WriteLine($"Пошук за виконавцем ({backendDev.FullName}): знайдено {backendItems.Count} задач(і).");
        Console.WriteLine($"Пошук за тегом 'backend': знайдено {backendTaggedItems.Count} задач(і).");

        // Поліморфізм та перевизначення методів
        PrintSection("4. Поліморфізм та перевизначення методів");

        Console.WriteLine("Поліморфний обхід List<WorkItem>");
        foreach (WorkItem item in project.Backlog)
        {
            Console.WriteLine(
                $"  {item.GetCategoryBadge()} {item.Code} -> Повна оцінка: {item.EstimateEffortHours():F1} год | Вартість: {item.EstimateCost():F2} грн");
        }

        Console.WriteLine();
        Console.WriteLine("Перевірка перевизначеного ChangeStatus() у BugReport");
        bool closedWithoutCause = bugReport.ChangeStatus(WorkItemStatus.Done);
        Console.WriteLine($"Спроба закрити Critical-баг без першопричини: {(closedWithoutCause ? "Успішно" : "Відхилено")}");

        bugReport.DocumentRootCause("Відсутня null-перевірка колекції Tags у TagFilterSpecification");
        bool closedWithCause = bugReport.ChangeStatus(WorkItemStatus.Done);
        Console.WriteLine($"Закриття після документування першопричини: {(closedWithCause ? "Успішно" : "Відхилено")}");

        featureTask.ChangeStatus(WorkItemStatus.InProgress);
        featureTask.ChangeStatus(WorkItemStatus.Done);
        techDebtTask.ChangeStatus(WorkItemStatus.InReview);

        Console.WriteLine();
        Console.WriteLine("Детальний поліморфний опис усіх задач");
        foreach (WorkItem item in project.Backlog)
        {
            Console.WriteLine(item.GetSummary());
            Console.WriteLine(new string('-', 72));
        }

        Console.WriteLine(techDebtTask.GetRefactoringImpactReport());
        Console.WriteLine();
        Console.WriteLine($"Журнал аудиту для {bugReport.Code}:");
        foreach (string auditEntry in bugReport.GetAuditTrail())
        {
            Console.WriteLine($"  {auditEntry}");
        }

        // Планування спринту та контроль місткості
        PrintSection("5. Планування спринту та контроль місткості");

        var sprint = new Sprint(
            number: 14,
            goal: "Реліз PDF-експорту та стабілізація фільтрації",
            startDate: new DateTime(2026, 11, 16),
            endDate: new DateTime(2026, 11, 30),
            capacityHours: 25.0,
            scrumMaster: qaEngineer);

        Console.WriteLine($"Додавання {featureTask.Code} ({featureTask.EstimateEffortHours():F1} год): {(sprint.TryAddItem(featureTask) ? "Додано" : "Відхилено")}");
        Console.WriteLine($"Додавання {bugReport.Code} ({bugReport.EstimateEffortHours():F1} год): {(sprint.TryAddItem(bugReport) ? "Додано" : "Відхилено")}");
        Console.WriteLine($"Додавання {techDebtTask.Code} ({techDebtTask.EstimateEffortHours():F1} год) при ліміті 25.0 год: {(sprint.TryAddItem(techDebtTask) ? "Додано" : "Відхилено (перевищено ємність)")}");

        sprint.AdjustCapacity(35.0);
        Console.WriteLine($"Розширено ємність спринту до 35.0 год. Повторне додавання {techDebtTask.Code}: {(sprint.TryAddItem(techDebtTask) ? "Додано" : "Відхилено")}");
        Console.WriteLine($"Заплановано годин: {sprint.GetPlannedHours():F1} год | Виконання: {sprint.GetCompletionPercentage():F1}%");

        project.AddSprint(sprint);
        Console.WriteLine();
        Console.WriteLine(sprint.GetSprintReport());

        // Підсумкова панель проєкту та оновлені профілі
        PrintSection("6. Підсумкова панель проєкту та статистика команди");

        bool withinBudget = project.IsWithinBudget(out decimal totalCost, out decimal remainingBudget);
        Console.WriteLine($"Перевірка бюджету: оцінена вартість = {totalCost:F2} грн, залишок = {remainingBudget:F2} грн, статус = {(withinBudget ? "OK" : "OVER BUDGET")}");
        Console.WriteLine();
        Console.WriteLine(project.GetProjectDashboard());
        Console.WriteLine();
        Console.WriteLine("Оновлені профілі команди:");
        foreach (Developer member in project.Team)
        {
            Console.WriteLine($"  {member.GetProfileSummary()}");
        }
    }

    private static void PrintHeader(string title)
    {
        Console.WriteLine(new string('=', 78));
        Console.WriteLine(title);
        Console.WriteLine(new string('=', 78));
    }

    private static void PrintSection(string title)
    {
        Console.WriteLine();
        Console.WriteLine($">>> {title}");
        Console.WriteLine(new string('-', 78));
    }
}
