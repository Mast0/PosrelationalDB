using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Абстрактний базовий клас для всіх елементів задач у трекері.
/// </summary>
public abstract class WorkItem
{
    // Приватне статичне поле для генерації унікальних ідентифікаторів коментарів
    private static int _nextCommentId = 100;

    // Приватні властивості для внутрішнього журналу аудиту змін
    private int AuditRevision { get; set; }
    private List<string> ChangeLog { get; set; }

    // Публічні властивості простих типів
    public string Code { get; set; }
    public string Title { get; set; }
    public string Description { get; set; }
    public WorkItemStatus Status { get; protected set; }
    public PriorityLevel Priority { get; set; }
    public double BaseEstimatedHours { get; set; }
    public DateTime CreatedAt { get; set; }

    // Публічні властивості — посилання на інші об'єкти
    public Developer? Assignee { get; private set; }
    public Developer Reporter { get; set; }

    // Публічні властивості — списки простих типів та об'єктів
    public List<string> Tags { get; set; }
    public List<Comment> Comments { get; set; }

    /// <summary>
    /// Захищений конструктор базового абстрактного класу.
    /// </summary>
    protected WorkItem(
        string code,
        string title,
        string description,
        PriorityLevel priority,
        double baseEstimatedHours,
        Developer reporter)
    {
        Code = string.IsNullOrWhiteSpace(code)
            ? throw new ArgumentException("Код задачі не може бути порожнім.", nameof(code))
            : code.Trim().ToUpperInvariant();
        Title = string.IsNullOrWhiteSpace(title)
            ? throw new ArgumentException("Назва задачі не може бути порожньою.", nameof(title))
            : title.Trim();
        Description = description?.Trim() ?? string.Empty;
        Priority = priority;
        BaseEstimatedHours = baseEstimatedHours > 0 ? baseEstimatedHours : 1.0;
        Reporter = reporter ?? throw new ArgumentNullException(nameof(reporter));
        Status = WorkItemStatus.Todo;
        CreatedAt = DateTime.Now;

        Tags = new List<string>();
        Comments = new List<Comment>();
        ChangeLog = new List<string>();

        RecordAudit("Створено задачу");
    }

    // Приватний метод реєстрації подій у журналі аудиту
    private void RecordAudit(string action)
    {
        AuditRevision++;
        ChangeLog.Add($"[rev.{AuditRevision}] {action}");
    }

    // Приватний метод нормалізації тегів до єдиного формату
    private string NormalizeTag(string rawTag)
    {
        string trimmed = rawTag.Trim().ToLowerInvariant();
        return string.Join('-', trimmed.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
    }

    /// <summary>
    /// Захищений допоміжний метод для фіксації аудиту з класів-нащадків.
    /// </summary>
    protected void LogNote(string note)
    {
        RecordAudit(note);
    }

    // Абстрактні методи — обов'язкові для реалізації в усіх класах-нащадках що є поліморфізмом
    public abstract double EstimateEffortHours();
    public abstract string GetCategoryBadge();

    /// <summary>
    /// Віртуальний метод переходу між статусами задачі; може бути перевизначений у нащадках.
    /// </summary>
    public virtual bool ChangeStatus(WorkItemStatus newStatus)
    {
        WorkItemStatus previousStatus = Status;
        Status = newStatus;
        RecordAudit($"Змінено статус: {previousStatus} -> {newStatus}");

        if (newStatus == WorkItemStatus.Done && previousStatus != WorkItemStatus.Done && Assignee is not null)
            Assignee.RegisterCompletedTask();

        return true;
    }

    /// <summary>
    /// Віртуальний метод формування повного опису задачі для розширення у класах-нащадках.
    /// </summary>
    public virtual string GetSummary()
    {
        var sb = new StringBuilder();
        string assigneeText = Assignee is not null ? Assignee.ToString() : "Не призначено";
        string tagsText = Tags.Count > 0 ? string.Join(", ", Tags.Select(t => $"#{t}")) : "немає";

        sb.AppendLine($"{GetCategoryBadge()} {Code}: {Title}");
        sb.AppendLine($"  Опис: {Description}");
        sb.AppendLine($"  Статус: {Status} | Пріоритет: {Priority} | Ревізій аудиту: {AuditRevision}");
        sb.AppendLine($"  Автор: {Reporter} | Виконавець: {assigneeText}");
        sb.AppendLine($"  Теги: {tagsText}");
        sb.AppendLine($"  Базова оцінка: {BaseEstimatedHours:F1} год | Повна оцінка (поліморфно): {EstimateEffortHours():F1} год | Вартість: {EstimateCost():F2} грн");
        sb.AppendLine($"  Коментарів: {Comments.Count}");
        return sb.ToString().TrimEnd();
    }

    // Перевантаження

    /// <summary>
    /// Призначає виконавця задачі.
    /// </summary>
    public void AssignTo(Developer developer)
    {
        Assignee = developer ?? throw new ArgumentNullException(nameof(developer));
        RecordAudit($"Призначено виконавця: {developer.FullName}");
    }

    /// <summary>
    /// Призначає виконавця задачі з фіксацією причини у внутрішньому коментарі.
    /// </summary>
    public void AssignTo(Developer developer, string reason)
    {
        AssignTo(developer);
        AddComment(developer, $"Призначено: {reason}", isInternalNote: true);
    }

    /// <summary>
    /// Додає готовий об'єкт коментаря до задачі.
    /// </summary>
    public void AddComment(Comment comment)
    {
        if (comment is null) throw new ArgumentNullException(nameof(comment));

        Comments.Add(comment);
        RecordAudit($"Додано коментар #{comment.Id} від {comment.Author.FullName}");
    }

    /// <summary>
    /// Створює та додає публічний коментар від автора.
    /// </summary>
    public void AddComment(Developer author, string text)
    {
        var comment = new Comment(_nextCommentId++, author, text, isInternalNote: false);
        AddComment(comment);
    }

    /// <summary>
    /// Створює та додає коментар з явним зазначенням видимості.
    /// </summary>
    public void AddComment(Developer author, string text, bool isInternalNote)
    {
        var comment = new Comment(_nextCommentId++, author, text, isInternalNote);
        AddComment(comment);
    }

    /// <summary>
    /// Додає один тег після нормалізації.
    /// </summary>
    public void AddTag(string tag)
    {
        if (string.IsNullOrWhiteSpace(tag)) return;

        string normalized = NormalizeTag(tag);
        if (!string.IsNullOrEmpty(normalized) && !Tags.Contains(normalized))
        {
            Tags.Add(normalized);
            RecordAudit($"Додано тег #{normalized}");
        }
    }

    /// <summary>
    /// Додає довільну кількість тегів за один виклик.
    /// </summary>
    public void AddTag(params string[] tags)
    {
        if (tags is null) return;

        foreach (string tag in tags)
            AddTag(tag);
    }

    /// <summary>
    /// Розраховує очікувану вартість виконання задачі, використовуючи поліморфний виклик EstimateEffortHours().
    /// </summary>
    public decimal EstimateCost()
    {
        if (Assignee is null)
            return 0m;

        return Assignee.CalculateWorkCost(EstimateEffortHours());
    }

    /// <summary>
    /// Повертає незмінну історію змін задачі.
    /// </summary>
    public IReadOnlyList<string> GetAuditTrail()
    {
        return ChangeLog.AsReadOnly();
    }
}
