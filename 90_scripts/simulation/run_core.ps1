$ErrorActionPreference = "Stop"

$repo = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path.Replace("\", "/")
$runDir = "$repo/99_build/vivado_impl_bmem_20261207"
$simDir = "$runDir/bmem_sim"
$tmpDir = "$runDir/tmp"
$appDir = "$runDir/appdata"
New-Item -ItemType Directory -Force -Path $simDir, $tmpDir, $appDir | Out-Null

$env:XILINX_LOCAL_USER_DATA = "no"
$env:TEMP = $tmpDir
$env:TMP = $tmpDir
$env:APPDATA = $appDir

$vivadoBin = "D:/AMDDesignTools/2025.2/Vivado/bin"
$xvlog = "$vivadoBin/xvlog.bat"
$xelab = "$vivadoBin/xelab.bat"
$xsim  = "$vivadoBin/xsim.bat"

$pkg = "$repo"
$glbl = "D:/AMDDesignTools/2025.2/Vivado/data/verilog/src/glbl.v"

Push-Location $simDir
try {
    Copy-Item -Force "D:/AMDDesignTools/2025.2/Vivado/data/xsim/xsim.ini" "$simDir/xsim.ini"

    $vFiles = @(
        "$repo/99_build/ip_generated/ip/bmem_196/sim/bmem_196.v",
        "$repo/99_build/ip_generated/ip/bmem_128/sim/bmem_128.v",
        "$repo/99_build/ip_generated/ip/bmem_29280/sim/bmem_29280.v",
        "$repo/99_build/ip_generated/ip/bmem_163/sim/bmem_163.v",
        $glbl
    )
    $svFiles = @(
        "$repo/05_tb/common/isa/npu_isa_pkg.sv"
    ) + (Get-ChildItem "$repo/04_rtl" -Recurse -Filter "*.sv" | Sort-Object FullName | ForEach-Object { $_.FullName.Replace("\", "/") }) + @(
        "$repo/05_tb/common/isa/csr_file.sv",
        "$repo/05_tb/common/isa/instruction_controller.sv",
        "$repo/05_tb/common/isa/instruction_decoder.sv",
        "$repo/05_tb/common/isa/perf_timer.sv",
        "$repo/05_tb/common/isa/register_file.sv",
        "$repo/05_tb/common/isa/scalar_alu.sv",
        "$repo/05_tb/common/dmem_port_mux.sv",
        "$repo/05_tb/common/external_dmem.sv",
        "$repo/05_tb/common/external_imem.sv",
        "$repo/05_tb/system/npu_tester.sv",
        "$repo/05_tb/system/npu_top.sv",
        "$repo/05_tb/system/tb_npu_top.sv"
    )

    Write-Output "=== XVLOG Verilog BMG IPs + glbl ($($vFiles.Count) files) ==="
    & $xvlog --relax -d FINAL_PROJECT @vFiles
    if ($LASTEXITCODE -ne 0) { throw "xvlog verilog failed: $LASTEXITCODE" }

    Write-Output "=== XVLOG SystemVerilog RTL + TB ($($svFiles.Count) files) ==="
    & $xvlog --sv --relax -i "$repo/05_tb/system" -d FINAL_PROJECT @svFiles
    if ($LASTEXITCODE -ne 0) { throw "xvlog sv failed: $LASTEXITCODE" }

    Write-Output "=== XELAB (with blk_mem_gen_v8_4_12 + unisims_ver + glbl) ==="
    & $xelab tb_npu_top glbl -s bmem13_snap --debug off --timescale 1ns/1ps -L blk_mem_gen_v8_4_12 -L unisims_ver -L unimacro_ver -L secureip
    if ($LASTEXITCODE -ne 0) { throw "xelab failed: $LASTEXITCODE" }

    $argsFile = "$simDir/xsim_args.f"
    @(
        "-testplusarg", "IMEM=$repo/02_data/scenarios/layerwise/imem.hex",
        "-testplusarg", "DMEM=$repo/02_data/scenarios/layerwise/dmem.hex",
        "-testplusarg", "GOLDEN=$repo/02_data/scenarios/layerwise/golden.hex",
        "-testplusarg", "OUTPUT=$simDir/results.hex",
        "-testplusarg", "IMEM_WORDS=274",
        "-testplusarg", "DMEM_WORDS=117665",
        "-testplusarg", "DUMP_BASE=268905372",
        "-testplusarg", "DUMP_WORDS=186",
        "-testplusarg", "LIMIT=300000",
        "-testplusarg", "REPORT_CAPTURE"
    ) | Set-Content -Path $argsFile -Encoding ASCII

    Write-Output "=== XSIM (MNIST ID0 FC1->FC2->FC3->ARGMAX with real BMG IP) ==="
    & $xsim bmem13_snap -f $argsFile -runall -onerror quit
    if ($LASTEXITCODE -ne 0) { throw "xsim failed: $LASTEXITCODE" }
} finally {
    Pop-Location
}
