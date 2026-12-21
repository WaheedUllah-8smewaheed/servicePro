using System;
using System.Collections.Generic;

namespace ServiceHubApi.Models.Entities;

public partial class JobsJobimage
{
    public long Id { get; set; }

    public string Image { get; set; } = null!;

    public DateTime UploadedAt { get; set; }

    public long JobId { get; set; }

    public virtual JobsJob Job { get; set; } = null!;
}
