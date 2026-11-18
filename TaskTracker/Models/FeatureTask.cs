using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Задача на розробку нової функціональності.
/// </summary>
public class FeatureTask : WorkItem
{
    // Приватна властивість коефіцієнта витрат на тестування
    private double TestingOverheadFactor { get; set; }

    // Публічні властивості простих типів та списку простих типів
    public int StoryPoints { get; set; }
    public bool IsCustomerFacing { get; set; }
    public string DesignDocUrl { get; set; }
    public List<string> AcceptanceCriteria { get; set; }

    /// <summary>
    /// Створює нову фіча-задачу та визначає накладні витрати на тестування.
    /// </summary>
    public FeatureTask(
        string code,
        string title,
        string description,
        PriorityLevel priority,
        double baseEstimatedHours,
        Developer reporter,
        int storyPoints,
        bool isCustomerFacing,
        string designDocUrl)
        : base(code, title, description, priority, baseEstimatedHours, reporter)
    {
        StoryPoints = Math.Max(1, storyPoints);
        IsCustomerFacing = isCustomerFacing;
        DesignDocUrl = designDocUrl?.Trim() ?? string.Empty;
        AcceptanceCriteria = new List<string>();
        TestingOverheadFactor = isCustomerFacing ? 0.30 : 0.20;
    }

    // Приватний метод оцінки додаткового буфера часу за складністю
    private double CalculateStoryPointBuffer()
    {
        if (StoryPoints >= 8)
            return 3.0;

        return StoryPoints >= 5 ? 1.5 : 0.5;
    }

    /// <summary>
    /// Повертає мітку типу задачі.
    /// </summary>
    public override string GetCategoryBadge() => "[FEATURE]";

    /// <summary>
    /// Поліморфний розрахунок трудовитрат з урахуванням тестування та буфера складності.
    /// </summary>
    public override double EstimateEffortHours()
    {
        return Math.Round(BaseEstimatedHours * (1.0 + TestingOverheadFactor) + CalculateStoryPointBuffer(), 1);
    }

    /// <summary>
    /// Перевизначає перехід статусу: забороняє закриття фічі без критеріїв приймання.
    /// </summary>
    public override bool ChangeStatus(WorkItemStatus newStatus)
    {
        if (newStatus == WorkItemStatus.Done && AcceptanceCriteria.Count == 0)
        {
            LogNote("Відхилено закриття: відсутні критерії приймання");
            return false;
        }

        return base.ChangeStatus(newStatus);
    }

    /// <summary>
    /// Розширює базовий опис деталями нової функціональності.
    /// </summary>
    public override string GetSummary()
    {
        var sb = new StringBuilder(base.GetSummary());
        sb.AppendLine();
        sb.AppendLine($"  Story Points: {StoryPoints} | Клієнтська фіча: {(IsCustomerFacing ? "Так" : "Ні")} | Дизайн-док: {DesignDocUrl}");
        string criteriaText = AcceptanceCriteria.Count > 0
            ? string.Join("; ", AcceptanceCriteria)
            : "не додано";
        sb.Append($"  Критерії приймання ({AcceptanceCriteria.Count}): {criteriaText}");
        return sb.ToString();
    }

    // Перевантаження

    /// <summary>
    /// Додає стандартний критерій приймання.
    /// </summary>
    public void AddAcceptanceCriterion(string criterion)
    {
        if (string.IsNullOrWhiteSpace(criterion)) return;

        AcceptanceCriteria.Add(criterion.Trim());
        LogNote($"Додано критерій приймання: {criterion.Trim()}");
    }

    /// <summary>
    /// Додає критерій приймання з опцією обов'язковості, що підвищує пріоритет задачі.
    /// </summary>
    public void AddAcceptanceCriterion(string criterion, bool isMandatory)
    {
        if (string.IsNullOrWhiteSpace(criterion)) return;

        string formatted = isMandatory ? $"[MUST] {criterion.Trim()}" : criterion.Trim();
        AcceptanceCriteria.Add(formatted);

        if (isMandatory && Priority < PriorityLevel.High)
            Priority = PriorityLevel.High;

        LogNote($"Додано критерій приймання: {formatted}");
    }
}
