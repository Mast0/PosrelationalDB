using System.Text;
using TaskTracker.Enums;

namespace TaskTracker.Models;

/// <summary>
/// Задача технічного боргу / рефакторингу.
/// </summary>
public class TechDebtTask : WorkItem
{
    // Приватна властивість коефіцієнта регресійного ризику
    private double RegressionRiskMultiplier { get; set; }

    // Публічні властивості простих типів та масиву рядків
    public string AffectedModule { get; set; }
    public int MaintainabilityGainScore { get; set; }
    public string[] ImpactedFiles { get; set; }

    /// <summary>
    /// Створює задачу технічного боргу та оцінює ризик регресії за кількістю зачеплених файлів.
    /// </summary>
    public TechDebtTask(
        string code,
        string title,
        string description,
        PriorityLevel priority,
        double baseEstimatedHours,
        Developer reporter,
        string affectedModule,
        int maintainabilityGainScore,
        string[] impactedFiles)
        : base(code, title, description, priority, baseEstimatedHours, reporter)
    {
        AffectedModule = string.IsNullOrWhiteSpace(affectedModule) ? "Core" : affectedModule.Trim();
        MaintainabilityGainScore = Math.Clamp(maintainabilityGainScore, 1, 10);
        ImpactedFiles = impactedFiles ?? Array.Empty<string>();
        RegressionRiskMultiplier = EvaluateRegressionRisk(ImpactedFiles.Length);
    }

    // Приватний метод оцінки множника ризику залежно від кількості змінюваних файлів
    private double EvaluateRegressionRisk(int fileCount)
    {
        return 1.0 + Math.Min(fileCount, 10) * 0.05;
    }

    /// <summary>
    /// Повертає мітку задачі технічного боргу.
    /// </summary>
    public override string GetCategoryBadge() => "[TECH-DEBT]";

    /// <summary>
    /// Поліморфний розрахунок трудовитрат з урахуванням коефіцієнта регресійного ризику.
    /// </summary>
    public override double EstimateEffortHours()
    {
        return Math.Round(BaseEstimatedHours * RegressionRiskMultiplier, 1);
    }

    /// <summary>
    /// Розширює базовий опис інформацією про модуль, індекс покращення та уражені файли.
    /// </summary>
    public override string GetSummary()
    {
        var sb = new StringBuilder(base.GetSummary());
        sb.AppendLine();
        string filesText = ImpactedFiles.Length > 0 ? string.Join(", ", ImpactedFiles) : "немає";
        sb.AppendLine($"  Модуль: {AffectedModule} | Індекс покращення підтримки: {MaintainabilityGainScore}/10");
        sb.Append($"  Уражені файли ({ImpactedFiles.Length}): {filesText}");
        return sb.ToString();
    }

    /// <summary>
    /// Формує детальний звіт про вплив рефакторингу та оцінку ризиків.
    /// </summary>
    public string GetRefactoringImpactReport()
    {
        string filesList = ImpactedFiles.Length > 0 ? string.Join(", ", ImpactedFiles) : "відсутні";
        return $"Звіт рефакторингу [{Code}] — Модуль: {AffectedModule} | Файлів ({ImpactedFiles.Length}): {filesList} | " +
               $"Коефіцієнт ризику: x{RegressionRiskMultiplier:F2} | Користь для підтримки: {MaintainabilityGainScore}/10";
    }
}
