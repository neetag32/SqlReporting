using CustomerReporting.Api.Data;
using Microsoft.AspNetCore.Mvc;

namespace CustomerReporting.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class CustomersController(CustomerRepository repository) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Search([FromQuery] string? search, CancellationToken ct)
    {
        var customers = await repository.SearchAsync(search, ct);
        return Ok(customers);
    }
}
