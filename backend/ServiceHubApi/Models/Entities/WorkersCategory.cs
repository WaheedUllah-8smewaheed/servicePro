using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WorkersCategory
{
    public long Id { get; set; }

    public string Name { get; set; } = null!;

    public string NameUr { get; set; } = null!;

    public string Slug { get; set; } = null!;

    public string? Icon { get; set; }

    public bool IsActive { get; set; }

    public virtual ICollection<JobsJob> JobsJob { get; set; } = new List<JobsJob>();

    public virtual ICollection<WorkersWorkerprofileCategories> WorkersWorkerprofileCategories { get; set; } = new List<WorkersWorkerprofileCategories>();
}
