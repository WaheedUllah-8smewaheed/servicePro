using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WorkersWorkerprofile
{
    public string? BusinessPhoto { get; set; }
    
    public long Id { get; set; }

    public string Bio { get; set; } = null!;

    public int ExperienceYears { get; set; }

    public string? ProfilePhoto { get; set; }

    public string CnicNumber { get; set; } = null!;

    public string? CnicFront { get; set; }

    public string? CnicBack { get; set; }

    public string? Selfie { get; set; }

    public string VerificationStatus { get; set; } = null!;

    public string RejectionReason { get; set; } = null!;

    public string Tier { get; set; } = null!;

    public decimal RatingAvg { get; set; }

    public int RatingCount { get; set; }

    public int JobsCompleted { get; set; }

    public bool IsAvailable { get; set; }

    public long UserId { get; set; }

    public virtual AccountsUser User { get; set; } = null!;

    public virtual ICollection<WorkersWorkerprofileAreas> WorkersWorkerprofileAreas { get; set; } = new List<WorkersWorkerprofileAreas>();

    public virtual ICollection<WorkersWorkerprofileCategories> WorkersWorkerprofileCategories { get; set; } = new List<WorkersWorkerprofileCategories>();
}
