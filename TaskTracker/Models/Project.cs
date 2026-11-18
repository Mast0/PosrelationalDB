using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Проєкт, що об'єднує команду розробників, беклог задач, спринти та контроль бюджету.
/// </summary>
public class Project
{
    // Приватна властивість виділеного бюджету проєкту
    private decimal AllocatedBudget { get; set; }

    // Публічні властивості простих типів, посилання на об'єкт та списків об'єктів
    public string Key { get; set; }
    public string Name { get; set; }
    public string Description { get; set; }
    public Developer TeamLead { get; set; }
    public List<Developer> Team { get; set; }
    public List<Sprint> Sprints { get; set; }
    public List<WorkItem> Backlog { get; set; }

    /// <summary>
    /// Створює проєкт, встановлює бюджет та автоматично додає тімліда до команди.
    /// </summary>
    public Project(
        string key,
        string name,
        string description,
        decimal allocatedBudget,
        Developer teamLead)
    {
        Key = string.IsNullOrWhiteSpace(key)
            ? throw new ArgumentException("Ключ проєкту не може бути порожнім.", nameof(key))
            : key.Trim().ToUpperInvariant();
        Name = string.IsNullOrWhiteSpace(name)
            ? throw new ArgumentException("Назва проєкту не може бути порожньою.", nameof(name))
            : name.Trim();
        Description = description?.Trim() ?? string.Empty;
        AllocatedBudget = allocatedBudget > 0 ? allocatedBudget : 0m;
        TeamLead = teamLead ?? throw new ArgumentNullException(nameof(teamLead));

        Team = new List<Developer> { teamLead };
        Sprints = new List<Sprint>();
        Backlog = new List<WorkItem>();
    }

    // Приватний метод підрахунку повної оціненої вартості всіх задач беклогу
    private decimal CalculateTotalEstimatedCost()
    {
        return Backlog.Sum(item => item.EstimateCost());
    }

    // Перевантаження

    /// <summary>
    /// Додає одну задачу до беклогу проєкту.
    /// </summary>
    public void AddWorkItem(WorkItem item)
    {
        if (item is null)
            throw new ArgumentNullException(nameof(item));

        if (!Backlog.Contains(item))
            Backlog.Add(item);
    }

    /// <summary>
    /// Додає пакет задач до беклогу проєкту.
    /// </summary>
    public void AddWorkItem(IEnumerable<WorkItem> items)
    {
        if (items is null)
            throw new ArgumentNullException(nameof(items));

        foreach (WorkItem item in items)
            AddWorkItem(item);
    }

    /// <summary>
    /// Шукає задачі за статусом.
    /// </summary>
    public List<WorkItem> FindItems(WorkItemStatus status)
    {
        return Backlog.Where(item => item.Status == status).ToList();
    }

    /// <summary>
    /// Шукає задачі за призначеним виконавцем.
    /// </summary>
    public List<WorkItem> FindItems(Developer assignee)
    {
        if (assignee is null)
            return new List<WorkItem>();

        return Backlog.Where(item => item.Assignee?.Id == assignee.Id).ToList();
    }

    /// <summary>
    /// Шукає задачі за тегом без урахування регістру.
    /// </summary>
    public List<WorkItem> FindItems(string tag)
    {
        if (string.IsNullOrWhiteSpace(tag))
            return new List<WorkItem>();

        string normalized = tag.Trim().ToLowerInvariant();
        return Backlog.Where(item => item.Tags.Contains(normalized)).ToList();
    }

    /// <summary>
    /// Додає нового учасника до команди проєкту без дублювання.
    /// </summary>
    public void AddTeamMember(Developer developer)
    {
        if (developer is null)
            throw new ArgumentNullException(nameof(developer));

        if (Team.All(m => m.Id != developer.Id))
            Team.Add(developer);
    }

    /// <summary>
    /// Реєструє спринт у проєкті.
    /// </summary>
    public void AddSprint(Sprint sprint)
    {
        if (sprint is null)
            throw new ArgumentNullException(nameof(sprint));

        if (!Sprints.Contains(sprint))
            Sprints.Add(sprint);
    }

    /// <summary>
    /// Перевіряє, чи вкладається поточний беклог у виділений приватний бюджет.
    /// </summary>
    public bool IsWithinBudget(out decimal estimatedCost, out decimal remainingBudget)
    {
        estimatedCost = CalculateTotalEstimatedCost();
        remainingBudget = AllocatedBudget - estimatedCost;
        return remainingBudget >= 0m;
    }

    /// <summary>
    /// Формує підсумкову аналітичну панель стану проєкту.
    /// </summary>
    public string GetProjectDashboard()
    {
        bool withinBudget = IsWithinBudget(out decimal estimatedCost, out decimal remainingBudget);
        double totalHours = Backlog.Sum(i => i.EstimateEffortHours());

        var sb = new StringBuilder();
        sb.AppendLine($"Проєкт [{Key}] {Name}");
        sb.AppendLine($"  Опис: {Description}");
        sb.AppendLine($"  Тімлід: {TeamLead} | Учасників команди: {Team.Count} | Спринтів: {Sprints.Count}");
        sb.AppendLine($"  Задач у беклозі: {Backlog.Count} | Сумарні трудовитрати: {totalHours:F1} год");
        sb.AppendLine($"  Бюджет: виділено {AllocatedBudget:F2} грн | Оцінена вартість: {estimatedCost:F2} грн | Залишок: {remainingBudget:F2} грн ({(withinBudget ? "У межах бюджету" : "Перевищення бюджету!")})");
        sb.AppendLine("  Розподіл за статусами:");
        foreach (WorkItemStatus status in Enum.GetValues<WorkItemStatus>())
        {
            int count = FindItems(status).Count;
            if (count > 0)
            {
                sb.AppendLine($"    * {status}: {count}");
            }
        }

        return sb.ToString().TrimEnd();
    }
}
