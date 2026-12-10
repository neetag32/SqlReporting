namespace CustomerReporting.Api.Models;

public sealed record CustomerSummaryDto(
    string Status,
    int CustomerCount,
    DateTime FirstCreatedAt,
    DateTime LastCreatedAt);
