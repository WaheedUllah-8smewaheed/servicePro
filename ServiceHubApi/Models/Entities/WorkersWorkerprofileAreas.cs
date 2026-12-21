using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class WorkersWorkerprofileAreas
{
    public long Id { get; set; }

    public long WorkerprofileId { get; set; }

    public long AreaId { get; set; }

    public virtual WorkersArea Area { get; set; } = null!;

    public virtual WorkersWorkerprofile Workerprofile { get; set; } = null!;
}
