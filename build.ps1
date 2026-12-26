$ErrorActionPreference = "Stop"

# --- Esc Rebind: сборка под обе версии + установка в Prism ---
# Loom 1.20.2 требует Gradle >= 9.9 и JVM 25, байткод компилируется в 21.

$root   = "C:\ERA 3.6\EscRebind"
$gradle = "C:\Gradle\gradle-9.9.4\bin\gradle.bat"
$java25 = "C:\Program Files\Eclipse Adoptium\jdk-25.0.4.101-hotspot"
$mods   = "C:\Users\NAVI\AppData\Roaming\PrismLauncher\instances\PvP 1.21.11\minecraft\mods"

$env:JAVA_HOME = $java25

Push-Location $root
try {
    foreach ($mc in @("1.21.4", "1.21.11")) {
        "=== build $mc ==="
        # кавычки обязательны: без них PowerShell режет значение по точкам
        & $gradle build "-Pmcver=$mc" --console=plain
        if ($LASTEXITCODE -ne 0) { throw "gradle build failed for $mc" }
    }
} finally {
    Pop-Location
}

Get-ChildItem "$root\build\libs" -Filter "*.jar" |
    Where-Object { $_.Name -notlike "*sources*" } |
    ForEach-Object { "JAR : $($_.Name)  ($([math]::Round($_.Length/1KB,1)) KB)" }

# ставим свежий 1.21.11 в инстанс, старые копии убираем
Get-ChildItem $mods -Filter "escrebind-*.jar" -ErrorAction SilentlyContinue | Remove-Item -Force
$jar = Get-ChildItem "$root\build\libs" -Filter "escrebind-*+1.21.11.jar" |
    Where-Object { $_.Name -notlike "*sources*" } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $jar) { throw "не нашёл jar для 1.21.11" }
Copy-Item $jar.FullName $mods -Force
"INSTALLED: $mods\$($jar.Name)"
