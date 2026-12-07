$ErrorActionPreference = "Stop"

$repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path.Replace("\", "/")
$simDir = "$repo/99_build/submission_$([guid]::NewGuid().ToString('N'))"
$tmpDir = "$repo/99_build/submission_prep_20261207/tmp"
$appDir = "$repo/99_build/submission_prep_20261207/appdata"
New-Item -ItemType Directory -Force -Path $simDir, $tmpDir, $appDir | Out-Null

$env:XILINX_LOCAL_USER_DATA = "no"
$env:TEMP = $tmpDir
$env:TMP = $tmpDir
$env:APPDATA = $appDir

$vivadoBin = "D:/AMDDesignTools/2025.2/Vivado/bin"
$xvlog = "$vivadoBin/xvlog.bat"
$xelab = "$vivadoBin/xelab.bat"
$xsim  = "$vivadoBin/xsim.bat"
$glbl  = "D:/AMDDesignTools/2025.2/Vivado/data/verilog/src/glbl.v"
$ipGen = "$repo/99_build/ip_generated/ip"

Push-Location $simDir
try {
    Copy-Item -Force "D:/AMDDesignTools/2025.2/Vivado/data/xsim/xsim.ini" "$simDir/xsim.ini"
    Copy-Item -Force "$repo/02_data/scenarios/submission/imem.hex"   "$simDir/imem.hex"
    Copy-Item -Force "$repo/02_data/scenarios/submission/dmem.hex"   "$simDir/dmem.hex"
    Copy-Item -Force "$repo/02_data/scenarios/submission/golden.hex" "$simDir/golden.hex"

    $vFiles = @(
        "$ipGen/bmem_196/sim/bmem_196.v",
        "$ipGen/bmem_128/sim/bmem_128.v",
        "$ipGen/bmem_29280/sim/bmem_29280.v",
        "$ipGen/bmem_163/sim/bmem_163.v",
        $glbl
    )
    $svFiles = @(
        "$repo/05_tb/common/npu_isa.sv"
    ) + (Get-ChildItem "$repo/04_rtl" -Recurse -Filter "*.sv" | Sort-Object FullName | ForEach-Object { $_.FullName.Replace("\", "/") }) + @(
        "$repo/05_tb/submission/npu_tester.sv",
        "$repo/05_tb/submission/tb_accelerator.sv"
    )

    Write-Output "=== XVLOG BMG IPs + glbl ($($vFiles.Count) files) ==="
    & $xvlog --relax @vFiles
    if ($LASTEXITCODE -ne 0) { throw "xvlog verilog failed: $LASTEXITCODE" }

    Write-Output "=== XVLOG Submission RTL + TB ($($svFiles.Count) files, ZERO defines) ==="
    & $xvlog --sv --relax @svFiles
    if ($LASTEXITCODE -ne 0) { throw "xvlog sv failed: $LASTEXITCODE" }

    Write-Output "=== XELAB (ZERO defines, real BMG IP) ==="
    & $xelab tb_accelerator glbl -s sub_snap --debug off --timescale 1ns/1ps -L blk_mem_gen_v8_4_12 -L unisims_ver -L unimacro_ver -L secureip
    if ($LASTEXITCODE -ne 0) { throw "xelab failed: $LASTEXITCODE" }

    Write-Output "=== XSIM (ZERO plusargs, 1-click runall) ==="
    & $xsim sub_snap -runall -onerror quit
    if ($LASTEXITCODE -ne 0) { throw "xsim failed: $LASTEXITCODE" }
} finally {
    Pop-Location
}
