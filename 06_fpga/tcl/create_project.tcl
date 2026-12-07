# Standalone Vivado 2025.2 project builder for AISSD Final Accelerator (BMEM)
# Usage:
#   vivado -mode batch -source create_project.tcl -tclargs <repository_abs_path> [run_impl=1] [run_sim=1]

set repo [file normalize [lindex $argv 0]]
set do_impl 1
set do_sim  1
if {[llength $argv] >= 2} { set do_impl [lindex $argv 1] }
if {[llength $argv] >= 3} { set do_sim  [lindex $argv 2] }

set proj_dir "$repo/99_build/vivado_project"
set_param general.maxThreads 6

create_project -force aissd_npu_final $proj_dir -part xc7a100tcsg324-1

# 1. Synthesis RTL sources (32 files, zero legacy files)
set rtl_files [list "$repo/04_rtl/accelerator_top.sv" "$repo/04_rtl/accumulator_postprocess/accumulator32.sv" "$repo/04_rtl/accumulator_postprocess/accumulator_lane.sv" "$repo/04_rtl/accumulator_postprocess/accumulator_postprocess.sv" "$repo/04_rtl/accumulator_postprocess/accumulator_update.sv" "$repo/04_rtl/accumulator_postprocess/arithmetic_rshift32.sv" "$repo/04_rtl/accumulator_postprocess/bias_align.sv" "$repo/04_rtl/accumulator_postprocess/pack_int8x4.sv" "$repo/04_rtl/accumulator_postprocess/postprocess_lane.sv" "$repo/04_rtl/accumulator_postprocess/relu32.sv" "$repo/04_rtl/accumulator_postprocess/saturate32_to8.sv" "$repo/04_rtl/accumulator_postprocess/sign_extend8_to32.sv" "$repo/04_rtl/accumulator_postprocess/signed_shifter32.sv" "$repo/04_rtl/common/delay_line.sv" "$repo/04_rtl/common/register_en.sv" "$repo/04_rtl/common/signed_adder32.sv" "$repo/04_rtl/controller/argmax_engine.sv" "$repo/04_rtl/controller/argmax_tracker.sv" "$repo/04_rtl/controller/argmax_unit.sv" "$repo/04_rtl/controller/argmax_update.sv" "$repo/04_rtl/controller/byte_select4.sv" "$repo/04_rtl/controller/dma_controller.sv" "$repo/04_rtl/controller/gemm_controller.sv" "$repo/04_rtl/controller/signed_compare8.sv" "$repo/04_rtl/controller/unpack_int8x4.sv" "$repo/04_rtl/mac_array/adder_tree4.sv" "$repo/04_rtl/mac_array/dot_product4.sv" "$repo/04_rtl/mac_array/mac_array.sv" "$repo/04_rtl/mac_array/signed_multiplier8.sv" "$repo/04_rtl/memory/bmem_single_port.sv" "$repo/04_rtl/memory/npu_memory_wrapper.sv" "$repo/04_rtl/memory/single_port_bram.sv"]
add_files -fileset sources_1 -norecurse $rtl_files

# 2. Block Memory Generator IP definitions (4 depths)
foreach depth {196 128 29280 163} {
    add_files -fileset sources_1 -norecurse "$repo/06_fpga/ip/bmem_$depth/bmem_$depth.xci"
}

set_property verilog_define USE_BMEM [get_filesets sources_1]
set_property top accelerator_top [get_filesets sources_1]

# 3. Timing constraints (100 MHz OOC)
add_files -fileset constrs_1 -norecurse "$repo/06_fpga/constraints/accelerator_top_ooc.xdc"

# 4. Simulation-only TB, external Tester, ISA, and external memory models (14 files)
set sim_files [list "$repo/05_tb/common/isa/npu_isa_pkg.sv" "$repo/05_tb/common/isa/csr_file.sv" "$repo/05_tb/common/isa/instruction_controller.sv" "$repo/05_tb/common/isa/instruction_decoder.sv" "$repo/05_tb/common/isa/perf_timer.sv" "$repo/05_tb/common/isa/register_file.sv" "$repo/05_tb/common/isa/scalar_alu.sv" "$repo/05_tb/common/dmem_port_mux.sv" "$repo/05_tb/common/external_imem.sv" "$repo/05_tb/common/external_dmem.sv" "$repo/05_tb/system/npu_tester.sv" "$repo/05_tb/system/npu_top.sv" "$repo/05_tb/system/final_project_monitor.svh" "$repo/05_tb/system/tb_npu_top.sv"]
add_files -fileset sim_1 -norecurse $sim_files
set_property top tb_npu_top [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]
set_property verilog_define {USE_BMEM FINAL_PROJECT} [get_filesets sim_1]
set_property include_dirs [list "$repo/05_tb/system"] [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]

set sim_plusargs [join [list \
    "-testplusarg" "\"IMEM=$repo/02_data/scenarios/layerwise/imem.hex\"" \
    "-testplusarg" "\"DMEM=$repo/02_data/scenarios/layerwise/dmem.hex\"" \
    "-testplusarg" "\"GOLDEN=$repo/02_data/scenarios/layerwise/golden.hex\"" \
    "-testplusarg" "\"OUTPUT=$repo/99_build/vivado_project/sim_results.hex\"" \
    "-testplusarg" "\"IMEM_WORDS=274\"" \
    "-testplusarg" "\"DMEM_WORDS=117665\"" \
    "-testplusarg" "\"DUMP_BASE=268905372\"" \
    "-testplusarg" "\"DUMP_WORDS=186\"" \
    "-testplusarg" "\"LIMIT=300000\"" \
    "-testplusarg" "REPORT_CAPTURE" \
] " "]
set_property -name {xsim.simulate.xsim.more_options} -value $sim_plusargs -objects [get_filesets sim_1]

# 5. Synthesis & Implementation run settings (matching verified final BMEM flow)
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt [get_runs synth_1]
set_property -name {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} -value {-mode out_of_context} -objects [get_runs synth_1]
set_property STEPS.PHYS_OPT_DESIGN.IS_ENABLED true [get_runs impl_1]
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]

# 6. Generate BMG IP outputs & OOC IP synthesis runs
foreach ip [get_ips] {
    set_property GENERATE_SYNTH_CHECKPOINT true [get_files [get_property IP_FILE $ip]]
}
generate_target all [get_ips]
foreach ip [get_ips] {
    create_ip_run [get_files [get_property IP_FILE $ip]]
}

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

if {$do_impl} {
    launch_runs synth_1 -jobs 6
    wait_on_run synth_1
    if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
        error "synth_1 failed: [get_property STATUS [get_runs synth_1]]"
    }
    launch_runs impl_1 -to_step route_design -jobs 6
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
        error "impl_1 failed: [get_property STATUS [get_runs impl_1]]"
    }
    open_run impl_1
    set summary_file [open "$repo/99_build/vivado_project/impl_check.txt" w]
    puts $summary_file "synth_1 | [get_property STATUS [get_runs synth_1]] | [get_property PROGRESS [get_runs synth_1]]"
    puts $summary_file "impl_1  | [get_property STATUS [get_runs impl_1]] | [get_property PROGRESS [get_runs impl_1]]"
    puts $summary_file "WNS [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]"
    puts $summary_file "WHS [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]"
    puts $summary_file "RAMB36E1 [llength [get_cells -hier -filter {REF_NAME == RAMB36E1}]]"
    puts $summary_file "RAMB18E1 [llength [get_cells -hier -filter {REF_NAME == RAMB18E1}]]"
    close $summary_file
    close_design
}

if {$do_sim} {
    launch_simulation -simset sim_1 -mode behavioral
    close_sim -force
}

close_project
puts "STANDALONE_VIVADO_PROJECT_OK"
exit
