using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Звіт про дефект / помилку в системі.
/// </summary>
public class BugReport : WorkItem
{
    // Приватна властивість часу на діагностику та локалізацію дефекту
    private double InvestigationBufferHours { get; set; }

    // Публічні властивості простих типів та списку простих типів
    public BugSeverity Severity { get; set; }
    public string AffectedVersion { get; set; }
    public string RootCause { get; set; }
    public List<string> ReproductionSteps { get; set; }

    /// <summary>
    /// Ініціалізує звіт про помилку та визначає час діагностики за критичністю.
    /// </summary>
    public BugReport(
        string code,
        string title,
        string description,
        PriorityLevel priority,
        double baseEstimatedHours,
        Developer reporter,
        BugSeverity severity,
        string affectedVersion)
        : base(code, title, description, priority, baseEstimatedHours, reporter)
    {
        Severity = severity;
        AffectedVersion = affectedVersion?.Trim() ?? "unknown";
        RootCause = string.Empty;
        ReproductionSteps = new List<string>();
        InvestigationBufferHours = ComputeInvestigationBuffer(severity);
    }

    // Приватний метод обчислення резерву часу на розслідування бага
    private double ComputeInvestigationBuffer(BugSeverity severity)
    {
        return severity switch
        {
            BugSeverity.Minor => 0.5,
            BugSeverity.Major => 1.5,
            BugSeverity.Critical => 3.0,
            BugSeverity.Blocker => 5.0,
            _ => 1.0
        };
    }

    /// <summary>
    /// Повертає мітку бага з урахуванням рівня критичності.
    /// </summary>
    public override string GetCategoryBadge() => $"[BUG:{Severity}]";

    /// <summary>
    /// Поліморфний розрахунок трудовитрат виправлення бага з часом на діагностику.
    /// </summary>
    public override double EstimateEffortHours()
    {
        return Math.Round(BaseEstimatedHours + InvestigationBufferHours, 1);
    }

    /// <summary>
    /// Перевизначає перехід статусу: критичні та блокуючі баги не можна закрити без вказаної першопричини.
    /// </summary>
    public override bool ChangeStatus(WorkItemStatus newStatus)
    {
        if (newStatus == WorkItemStatus.Done
            && Severity >= BugSeverity.Critical
            && string.IsNullOrWhiteSpace(RootCause))
        {
            LogNote("Відхилено закриття критичного бага: не задокументовано першопричину");
            return false;
        }

        return base.ChangeStatus(newStatus);
    }

    /// <summary>
    /// Розширює базовий опис кроками відтворення та задокументованою першопричиною.
    /// </summary>
    public override string GetSummary()
    {
        var sb = new StringBuilder(base.GetSummary());
        sb.AppendLine();
        string rootCauseText = string.IsNullOrWhiteSpace(RootCause) ? "ще не визначено" : RootCause;
        sb.AppendLine($"  Критичність: {Severity} | Уражена версія: {AffectedVersion} | Першопричина: {rootCauseText}");
        string stepsText = ReproductionSteps.Count > 0
            ? string.Join(" -> ", ReproductionSteps)
            : "кроки не вказано";
        sb.Append($"  Кроки відтворення ({ReproductionSteps.Count}): {stepsText}");
        return sb.ToString();
    }

    /// <summary>
    /// Додає крок до списку кроків відтворення дефекту.
    /// </summary>
    public void AddReproductionStep(string step)
    {
        if (string.IsNullOrWhiteSpace(step)) return;

        ReproductionSteps.Add(step.Trim());
        LogNote($"Додано крок відтворення #{ReproductionSteps.Count}");
    }

    /// <summary>
    /// Фіксує технічну першопричину бага та реєструє це в журналі аудиту.
    /// </summary>
    public void DocumentRootCause(string rootCause)
    {
        if (string.IsNullOrWhiteSpace(rootCause))
            throw new ArgumentException("Першопричина не може бути порожньою.", nameof(rootCause));

        RootCause = rootCause.Trim();
        LogNote($"Задокументовано першопричину: {RootCause}");
    }
}
