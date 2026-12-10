using System.Diagnostics;

namespace CustomerReporting.Api.Services;

/// <summary>
/// Starts a deployed SSIS package through dtexec. Configure paths per environment.
/// In production, prefer a controlled SQL Agent/SSISDB execution service with authorization,
/// audit logging, timeout handling, and restricted permissions.
/// </summary>
public sealed class SsisPackageRunner(IConfiguration configuration, ILogger<SsisPackageRunner> logger)
{
    public async Task<(int ExitCode, string Output)> RunAsync(CancellationToken ct)
    {
        var executable = configuration["SSIS:DtexecPath"];
        var package = configuration["SSIS:PackagePath"];

        if (string.IsNullOrWhiteSpace(executable) || string.IsNullOrWhiteSpace(package))
            throw new InvalidOperationException(
                "Configure SSIS:DtexecPath and SSIS:PackagePath after deploying the package.");

        if (!File.Exists(executable))
            throw new FileNotFoundException("dtexec executable was not found.", executable);

        var start = new ProcessStartInfo
        {
            FileName = executable,
            UseShellExecute = false,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            CreateNoWindow = true
        };
        start.ArgumentList.Add("/ISSERVER");
        start.ArgumentList.Add(package);

        using var process = new Process { StartInfo = start };
        process.Start();

        var stdoutTask = process.StandardOutput.ReadToEndAsync(ct);
        var stderrTask = process.StandardError.ReadToEndAsync(ct);
        await process.WaitForExitAsync(ct);

        var output = (await stdoutTask) + Environment.NewLine + (await stderrTask);
        logger.LogInformation("SSIS package completed with exit code {ExitCode}", process.ExitCode);
        return (process.ExitCode, output);
    }
}
