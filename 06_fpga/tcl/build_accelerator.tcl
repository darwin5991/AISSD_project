set repo    [file normalize [lindex $argv 0]]
set runDir  [file normalize [lindex $argv 1]]
set pkg     "$repo"
set projDir "$runDir/project"
set rptDir  "$runDir/reports"
file mkdir $rptDir

set_param general.maxThreads 6

create_project -force aissd_npu_bmem13 $projDir -part xc7a100tcsg324-1

# 1. 13 consolidated RTL files (direct BMG IP instantiation)
set rtl_files [list "$repo/04_rtl/accelerator_top.sv" "$repo/04_rtl/accumulator_postprocess/accumulator32.sv" "$repo/04_rtl/accumulator_postprocess/accumulator_lane.sv" "$repo/04_rtl/accumulator_postprocess/accumulator_postprocess.sv" "$repo/04_rtl/accumulator_postprocess/postprocess_lane.sv" "$repo/04_rtl/controller/argmax_engine.sv" "$repo/04_rtl/controller/argmax_unit.sv" "$repo/04_rtl/controller/dma_controller.sv" "$repo/04_rtl/controller/gemm_controller.sv" "$repo/04_rtl/mac_array/adder_tree4.sv" "$repo/04_rtl/mac_array/dot_product4.sv" "$repo/04_rtl/mac_array/mac_array.sv" "$repo/04_rtl/memory/npu_memory_wrapper.sv"]
add_files -fileset sources_1 -norecurse $rtl_files

# 2. Local copies of the 4 BMG XCI definitions
foreach depth {196 128 29280 163} {
    add_files -fileset sources_1 -norecurse "$repo/06_fpga/ip/bmem_$depth/bmem_$depth.xci"
}

set_property top accelerator_top [get_filesets sources_1]

# 3. Timing constraints (100 MHz OOC)
add_files -fileset constrs_1 -norecurse "$repo/06_fpga/constraints/accelerator_top_ooc.xdc"

# 4. Simulation-only TB, external Tester, ISA, and external memory models (14 files)
set sim_files [list "$repo/05_tb/common/isa/npu_isa_pkg.sv" "$repo/05_tb/common/isa/csr_file.sv" "$repo/05_tb/common/isa/instruction_controller.sv" "$repo/05_tb/common/isa/instruction_decoder.sv" "$repo/05_tb/common/isa/perf_timer.sv" "$repo/05_tb/common/isa/register_file.sv" "$repo/05_tb/common/isa/scalar_alu.sv" "$repo/05_tb/common/dmem_port_mux.sv" "$repo/05_tb/common/external_imem.sv" "$repo/05_tb/common/external_dmem.sv" "$repo/05_tb/system/npu_tester.sv" "$repo/05_tb/system/npu_top.sv" "$repo/05_tb/system/final_project_monitor.svh" "$repo/05_tb/system/tb_npu_top.sv"]
add_files -fileset sim_1 -norecurse $sim_files
set_property top tb_npu_top [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]
set_property verilog_define FINAL_PROJECT [get_filesets sim_1]
set_property include_dirs [list "$repo/05_tb/system"] [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]

set sim_plusargs [join [list \
    "-testplusarg" "\"IMEM=$repo/02_data/scenarios/layerwise/imem.hex\"" \
    "-testplusarg" "\"DMEM=$repo/02_data/scenarios/layerwise/dmem.hex\"" \
    "-testplusarg" "\"GOLDEN=$repo/02_data/scenarios/layerwise/golden.hex\"" \
    "-testplusarg" "\"OUTPUT=$runDir/sim_results.hex\"" \
    "-testplusarg" "\"IMEM_WORDS=274\"" \
    "-testplusarg" "\"DMEM_WORDS=117665\"" \
    "-testplusarg" "\"DUMP_BASE=268905372\"" \
    "-testplusarg" "\"DUMP_WORDS=186\"" \
    "-testplusarg" "\"LIMIT=300000\"" \
    "-testplusarg" "REPORT_CAPTURE" \
] " "]
set_property -name {xsim.simulate.xsim.more_options} -value $sim_plusargs -objects [get_filesets sim_1]

# 5. Exact synthesis & implementation settings matching create_project.tcl
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt [get_runs synth_1]
set_property -name {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} -value {-mode out_of_context} -objects [get_runs synth_1]
set_property STEPS.PHYS_OPT_DESIGN.IS_ENABLED true [get_runs impl_1]
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]

# 6. Generate BMG IP outputs & OOC runs
foreach ip [get_ips] {
    set_property GENERATE_SYNTH_CHECKPOINT true [get_files [get_property IP_FILE $ip]]
}
generate_target all [get_ips]
foreach ip [get_ips] {
    create_ip_run [get_files [get_property IP_FILE $ip]]
}
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# 7. Run synthesis (behavioral simulation verified via run_bmem_sim.ps1)
launch_runs synth_1 -jobs 6
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
    error "synth_1 failed: [get_property STATUS [get_runs synth_1]]"
}

# 9. Run implementation through route_design
launch_runs impl_1 -to_step route_design -jobs 6
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "impl_1 failed: [get_property STATUS [get_runs impl_1]]"
}

# 10. Open routed design and emit summary & reports
open_run impl_1
report_timing_summary -file "$rptDir/timing_summary_routed.rpt"
report_utilization    -file "$rptDir/utilization_routed.rpt"
report_power          -file "$rptDir/power_routed.rpt"

set f [open "$rptDir/summary.txt" w]
puts $f "synth_1  | [get_property STATUS [get_runs synth_1]] | [get_property PROGRESS [get_runs synth_1]]"
puts $f "impl_1   | [get_property STATUS [get_runs impl_1]] | [get_property PROGRESS [get_runs impl_1]]"
puts $f "WNS      | [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]"
puts $f "WHS      | [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]"
puts $f "RAMB36E1 | [llength [get_cells -hier -filter {REF_NAME == RAMB36E1}]]"
puts $f "RAMB18E1 | [llength [get_cells -hier -filter {REF_NAME == RAMB18E1}]]"
puts $f "DSP48E1  | [llength [get_cells -hier -filter {REF_NAME == DSP48E1}]]"
close $f

close_design
close_project
puts "BMEM13_SIM_AND_ROUTE_OK"
exit
