param ( 
    [Parameter(Mandatory)]
    [string] $DotnetInstallDir,
    [Parameter(Mandatory)]
    [string] $RepoRoot
)

Write-Host "Installing additional dotnet SDKs for integration tests."

$eng = $PSScriptRoot
. $eng/common/tools.ps1

$globalJson = Get-Content $RepoRoot/global.json | ConvertFrom-Json
$sdkArchitectures = @("x86")

foreach ($sdkArchitecture in $sdkArchitectures) { 
    # Preview SDKs may not publish x86 builds, while integration tests still need an x86 runtime.
    $version = if ($sdkArchitecture -eq "x86" -and $globalJson.test.x86DotnetSdkVersion) {
        $globalJson.test.x86DotnetSdkVersion
    }
    else {
        $globalJson.sdk.version
    }
    $dotnetRoot = "$DotnetInstallDir/dotnet-sdk-$sdkArchitecture"

    InstallDotNetSdk -dotnetRoot $dotnetRoot -version $version -architecture $sdkArchitecture -noPath
}