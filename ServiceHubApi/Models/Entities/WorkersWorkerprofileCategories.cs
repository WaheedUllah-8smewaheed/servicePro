using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WorkersWorkerprofileCategories
{
    public long Id { get; set; }

    public long WorkerprofileId { get; set; }

    public long CategoryId { get; set; }

    public virtual WorkersCategory Category { get; set; } = null!;

    public virtual WorkersWorkerprofile Workerprofile { get; set; } = null!;
}
