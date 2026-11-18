using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Спринт, що обмежує навантаження за ємністю годин.
/// </summary>
public class Sprint
{
    // Приватна властивість планової ємності спринту в годинах
    private double CapacityHours { get; set; }

    // Публічні властивості простих типів, посилання на об'єкт та списку об'єктів
    public int Number { get; set; }
    public string Goal { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public Developer ScrumMaster { get; set; }
    public List<WorkItem> Items { get; set; }

    /// <summary>
    /// Ініціалізує спринт із заданою метою, періодом, ємністю та скрам-майстром.
    /// </summary>
    public Sprint(
        int number,
        string goal,
        DateTime startDate,
        DateTime endDate,
        double capacityHours,
        Developer scrumMaster)
    {
        Number = number;
        Goal = string.IsNullOrWhiteSpace(goal) ? $"Спринт #{number}" : goal.Trim();
        StartDate = startDate;
        EndDate = endDate;
        CapacityHours = capacityHours > 0 ? capacityHours : 40.0;
        ScrumMaster = scrumMaster ?? throw new ArgumentNullException(nameof(scrumMaster));
        Items = new List<WorkItem>();
    }

    // Приватний метод перевірки перевищення допустимої ємності спринту
    private bool ExceedsCapacity(double additionalHours)
    {
        return GetPlannedHours() + additionalHours > CapacityHours;
    }

    /// <summary>
    /// Намагається додати задачу до спринту; відхиляє, якщо вичерпано доступні години.
    /// </summary>
    public bool TryAddItem(WorkItem item)
    {
        if (item is null)
            throw new ArgumentNullException(nameof(item));

        double itemHours = item.EstimateEffortHours();
        if (ExceedsCapacity(itemHours))
            return false;

        if (!Items.Contains(item))
            Items.Add(item);

        return true;
    }

    /// <summary>
    /// Коригує доступну ємність спринту в годинах.
    /// </summary>
    public void AdjustCapacity(double newCapacityHours)
    {
        if (newCapacityHours > 0)
            CapacityHours = newCapacityHours;
    }

    /// <summary>
    /// Підраховує сумарну поліморфну оцінку годин усіх задач у спринті.
    /// </summary>
    public double GetPlannedHours()
    {
        return Math.Round(Items.Sum(i => i.EstimateEffortHours()), 1);
    }

    /// <summary>
    /// Обчислює відсоток завершених задач у спринті.
    /// </summary>
    public double GetCompletionPercentage()
    {
        if (Items.Count == 0)
            return 0.0;

        int doneCount = Items.Count(i => i.Status == WorkItemStatus.Done);
        return Math.Round((double)doneCount / Items.Count * 100.0, 1);
    }

    /// <summary>
    /// Формує детальний звіт про стан спринту.
    /// </summary>
    public string GetSprintReport()
    {
        var sb = new StringBuilder();
        sb.AppendLine($"Спринт #{Number}: «{Goal}» ({StartDate:yyyy-MM-dd} — {EndDate:yyyy-MM-dd})");
        sb.AppendLine($"  Скрам-майстер: {ScrumMaster}");
        sb.AppendLine($"  Завантаженість: {GetPlannedHours():F1} / {CapacityHours:F1} год | Прогрес: {GetCompletionPercentage():F1}% ({Items.Count(i => i.Status == WorkItemStatus.Done)} з {Items.Count} завершено)");
        sb.AppendLine("  Задачі у спринті:");
        foreach (WorkItem item in Items)
        {
            sb.AppendLine($"    - {item.GetCategoryBadge()} {item.Code} «{item.Title}» | Статус: {item.Status} | {item.EstimateEffortHours():F1} год");
        }

        return sb.ToString().TrimEnd();
    }
}
