using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WorkersArea
{
    public long Id { get; set; }

    public string City { get; set; } = null!;

    public string Name { get; set; } = null!;

    public bool IsActive { get; set; }

    public virtual ICollection<JobsJob> JobsJob { get; set; } = new List<JobsJob>();

    public virtual ICollection<WorkersWorkerprofileAreas> WorkersWorkerprofileAreas { get; set; } = new List<WorkersWorkerprofileAreas>();
}
