param ( 
    [Parameter(Mandatory)]
    [string] $DotnetInstallDir,
    [Parameter(Mandatory)]
    [string] $RepoRoot
)

Write-Host "Installing additional dotnet runtimes for integration tests."

$eng = $PSScriptRoot
. $eng/common/tools.ps1

# .NET 12 no longer ships a Windows x86 SDK, so install the x86 runtime instead. It contains everything
# the integration tests use: dotnet.exe, hostfxr and Microsoft.NETCore.App. Use the runtime version bundled
# with the x64 SDK from global.json, so both architectures stay on the same runtime.
$globalJson = Get-Content $RepoRoot/global.json | ConvertFrom-Json
$sdkVersion = $globalJson.sdk.version
$bundledVersionsProps = Join-Path $DotnetInstallDir "sdk/$sdkVersion/Microsoft.NETCoreSdk.BundledVersions.props"
$runtimeVersion = (Select-Xml -Path $bundledVersionsProps -XPath "//*[local-name()='BundledNETCoreAppPackageVersion']").Node.InnerText
if (-not $runtimeVersion) {
    throw "Could not read BundledNETCoreAppPackageVersion from '$bundledVersionsProps'."
}

$architectures = @("x86")

foreach ($architecture in $architectures) {
    # The folder keeps its historical name because the integration tests look for it.
    $dotnetRoot = "$DotnetInstallDir/dotnet-sdk-$architecture"

    InstallDotNet -dotnetRoot $dotnetRoot -version $runtimeVersion -architecture $architecture -runtime 'dotnet' -runtimeSourceFeed $runtimeSourceFeed -runtimeSourceFeedKey $runtimeSourceFeedKey -noPath
}