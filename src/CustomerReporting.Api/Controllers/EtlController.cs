using CustomerReporting.Api.Services;
using Microsoft.AspNetCore.Mvc;

namespace CustomerReporting.Api.Controllers;

[ApiController]
[Route("api/etl")]
public sealed class EtlController(SsisPackageRunner runner, ILogger<EtlController> logger) : ControllerBase
{
    [HttpPost("run")]
    public async Task<IActionResult> Run(CancellationToken ct)
    {
        try
        {
            var (exitCode, output) = await runner.RunAsync(ct);
            if (exitCode != 0)
                return StatusCode(StatusCodes.Status500InternalServerError,
                    new { message = "SSIS package execution failed.", exitCode, output });

            return Ok(new { message = "SSIS package completed.", exitCode, output });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (FileNotFoundException ex)
        {
            logger.LogError(ex, "SSIS runtime executable missing.");
            return Problem(ex.Message);
        }
    }
}
