namespace TaskTracker.Models;

/// <summary>
/// Представляє учасника команди розробки.
/// </summary>
public class Developer
{
    // Приватні властивості
    private decimal HourlyRate { get; set; }
    private int CompletedTasksCount { get; set; }

    // Публічні властивості простих типів та масиву простих типів
    public int Id { get; set; }
    public string FullName { get; set; }
    public string Email { get; set; }
    public string Role { get; set; }
    public int YearsOfExperience { get; set; }
    public string[] Skills { get; set; }

    /// <summary>
    /// Ініціалізує об'єкт розробника з перевіркою коректності email та нормалізацією ставки.
    /// </summary>
    public Developer(
        int id,
        string fullName,
        string email,
        string role,
        int yearsOfExperience,
        decimal hourlyRate,
        string[] skills)
    {
        if (!ValidateEmail(email))
            throw new ArgumentException($"Некоректний email розробника: '{email}'.", nameof(email));

        Id = id;
        FullName = string.IsNullOrWhiteSpace(fullName)
            ? throw new ArgumentException("Ім'я розробника не може бути порожнім.", nameof(fullName))
            : fullName.Trim();
        Email = email.Trim();
        Role = string.IsNullOrWhiteSpace(role) ? "Developer" : role.Trim();
        YearsOfExperience = Math.Max(0, yearsOfExperience);
        HourlyRate = NormalizeRate(hourlyRate);
        Skills = skills ?? Array.Empty<string>();
        CompletedTasksCount = 0;
    }

    // Приватний метод валідації електронної пошти
    private bool ValidateEmail(string email)
    {
        return !string.IsNullOrWhiteSpace(email)
            && email.Contains('@')
            && email.Contains('.');
    }

    // Приватний метод гарантування мінімально допустимої погодинної ставки
    private decimal NormalizeRate(decimal rate)
    {
        return rate < 10m ? 10m : rate;
    }

    /// <summary>
    /// Публічний метод для контрольованої зміни приватної погодинної ставки.
    /// </summary>
    public void UpdateHourlyRate(decimal newRate)
    {
        HourlyRate = NormalizeRate(newRate);
    }

    /// <summary>
    /// Розраховує вартість роботи розробника за задану кількість годин на основі приватної ставки.
    /// </summary>
    public decimal CalculateWorkCost(double hours)
    {
        if (hours <= 0)
            return 0m;

        return Math.Round(HourlyRate * (decimal)hours, 2);
    }

    /// <summary>
    /// Перевіряє, чи володіє розробник вказаною технологією або навичкою.
    /// </summary>
    public bool HasSkill(string skill)
    {
        if (string.IsNullOrWhiteSpace(skill))
            return false;

        return Skills.Any(s => s.Equals(skill.Trim(), StringComparison.OrdinalIgnoreCase));
    }

    /// <summary>
    /// Збільшує приватний лічильник завершених задач при закритті задачі.
    /// </summary>
    public void RegisterCompletedTask()
    {
        CompletedTasksCount++;
    }

    /// <summary>
    /// Повертає форматований опис профілю розробника.
    /// </summary>
    public string GetProfileSummary()
    {
        string skillsText = Skills.Length > 0 ? string.Join(", ", Skills) : "не вказано";
        return $"[#{Id}] {FullName} | Роль: {Role} | Досвід: {YearsOfExperience} р. | Email: {Email} | Навички: [{skillsText}] | Завершено задач: {CompletedTasksCount}";
    }

    /// <summary>
    /// Перевизначене рядкове представлення об'єкта розробника.
    /// </summary>
    public override string ToString()
    {
        return $"{FullName} ({Role})";
    }
}
