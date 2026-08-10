# run-local.ps1 - download portable JDK 17 and Maven if missing, then run the Spring Boot app
# Usage: Open PowerShell as Administrator (if required) and run: .\run-local.ps1

Set-StrictMode -Version Latest
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Push-Location $root

# Locations
$jdkDir = Join-Path $root ".localjdk"
$mavenDir = Join-Path $root ".localmaven"

function Ensure-Dir($d){ if(-not (Test-Path $d)){ New-Item -ItemType Directory -Path $d | Out-Null } }
Ensure-Dir $jdkDir; Ensure-Dir $mavenDir

# Check for java and mvn
$java = Get-Command java -ErrorAction SilentlyContinue
$mvn = Get-Command mvn -ErrorAction SilentlyContinue
if($java -and $mvn){ Write-Host "Found system java and mvn - using them"; & mvn -Dspring-boot.run.profiles=default -Dspring-boot.run.jvmArguments='-Dspring.h2.console.enabled=true' spring-boot:run; Pop-Location; exit }

# If missing, download Temurin JDK and Apache Maven (only once)
if(-not $java){
  if(-not (Test-Path (Join-Path $jdkDir 'bin\java.exe'))){
    Write-Host "Downloading Temurin JDK 17 (x64) ..."
    $jdkUrl = 'https://github.com/adoptium/temurin17-binaries/releases/latest/download/OpenJDK17U-jdk_x64_windows_hotspot.zip'
    $zip = Join-Path $jdkDir 'jdk.zip'
    Invoke-WebRequest -Uri $jdkUrl -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $jdkDir -Force
    Remove-Item $zip
    # move contents up if nested
    $sub = Get-ChildItem $jdkDir | Where-Object { $_.PSIsContainer } | Select-Object -First 1
    if($sub){ Get-ChildItem $sub.FullName | Move-Item -Destination $jdkDir -Force; Remove-Item $sub.FullName -Recurse -Force }
  }
}
if(-not $mvn){
  if(-not (Test-Path (Join-Path $mavenDir 'bin\mvn.cmd'))){
    Write-Host "Downloading Apache Maven ..."
    $mvnUrl = 'https://dlcdn.apache.org/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip'
    $zip = Join-Path $mavenDir 'maven.zip'
    Invoke-WebRequest -Uri $mvnUrl -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $mavenDir -Force
    Remove-Item $zip
    $sub = Get-ChildItem $mavenDir | Where-Object { $_.PSIsContainer } | Select-Object -First 1
    if($sub){ Get-ChildItem $sub.FullName | Move-Item -Destination $mavenDir -Force; Remove-Item $sub.FullName -Recurse -Force }
  }
}

# Set PATH to use local java and maven
$oldPath = $env:PATH
$jdkBin = Join-Path $jdkDir 'bin'
$mavenBin = Join-Path $mavenDir 'bin'
$env:PATH = "$jdkBin;$mavenBin;$env:PATH"
Write-Host "Using JDK from: $jdkBin"
Write-Host "Using Maven from: $mavenBin"

# Run the app
& mvn -Dspring-boot.run.profiles=default -Dspring-boot.run.jvmArguments='-Dspring.h2.console.enabled=true' spring-boot:run

# restore path
$env:PATH = $oldPath
Pop-Location
