namespace CustomerReporting.Api.Models;

public sealed record CustomerDto(
    int CustomerId,
    string CustomerNumber,
    string FullName,
    string Email,
    string Status,
    DateTime CreatedAt);
