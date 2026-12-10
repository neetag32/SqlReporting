using CustomerReporting.Api.Data;
using Microsoft.AspNetCore.Mvc;

namespace CustomerReporting.Api.Controllers;

[ApiController]
[Route("api/reports")]
public sealed class ReportsController(ReportRepository repository) : ControllerBase
{
    [HttpGet("customer-summary")]
    public async Task<IActionResult> CustomerSummary(
        [FromQuery] DateTime from,
        [FromQuery] DateTime to,
        CancellationToken ct)
    {
        if (from == default || to == default || from.Date > to.Date)
            return BadRequest("Provide a valid date range where from is on or before to.");

        return Ok(await repository.GetCustomerSummaryAsync(from, to, ct));
    }
}
