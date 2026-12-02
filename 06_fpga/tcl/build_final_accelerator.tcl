# root, out, synth|implement|power|project, inferred|bmem, optional IP directory
set root [lindex $argv 0]
set out [lindex $argv 1]
set stage [lindex $argv 2]
set memory [lindex $argv 3]
set ipdir [lindex $argv 4]
set_param general.maxThreads 6
proc reports {out prefix} {
    report_utilization -hierarchical -file $out/${prefix}_utilization_hier.rpt
    report_utilization -file $out/${prefix}_utilization.rpt
    report_timing_summary -delay_type min_max -report_unconstrained -check_timing_verbose -file $out/${prefix}_timing_summary.rpt
    report_timing -delay_type max -max_paths 20 -sort_by group -file $out/${prefix}_critical_setup.rpt
    report_timing -delay_type min -max_paths 20 -sort_by group -file $out/${prefix}_critical_hold.rpt
    report_drc -file $out/${prefix}_drc.rpt
    check_timing -verbose -file $out/${prefix}_check_timing.rpt
    report_clocks -file $out/${prefix}_clocks.rpt
}
if {$stage eq "synth"} {
    create_project -in_memory -part xc7a100tcsg324-1
    set f [open $out/sources.txt r]
    foreach src [split [read $f] "\n"] {
        if {[string trim $src] ne ""} {read_verilog -sv [string trim $src]}
    }
    close $f
    if {$memory eq "bmem"} {
        set_property verilog_define USE_BMEM [current_fileset]
        foreach depth {196 128 29280 163} {read_ip $ipdir/ip/bmem_$depth/bmem_$depth.xci}
    }
    read_xdc $root/06_fpga/constraints/accelerator_top_ooc.xdc
    synth_design -top accelerator_top -part xc7a100tcsg324-1 -mode out_of_context -flatten_hierarchy rebuilt
    write_checkpoint $out/synth.dcp
    reports $out synth
    puts "FINAL_SYNTH_COMPLETE"
} elseif {$stage eq "implement"} {
    open_checkpoint $out/synth.dcp
    opt_design
    place_design
    phys_opt_design
    route_design
    write_checkpoint $out/routed.dcp
    reports $out routed
    report_route_status -file $out/routed_route_status.rpt
    set wns [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
    set whs [get_property SLACK [get_timing_paths -delay_type min -max_paths 1]]
    set setup_bad [llength [get_timing_paths -delay_type max -slack_lesser_than 0 -max_paths 100000]]
    set hold_bad [llength [get_timing_paths -delay_type min -slack_lesser_than 0 -max_paths 100000]]
    set f [open $out/routed_gate.json w]
    puts $f "{\"wns_ns\":$wns,\"whs_ns\":$whs,\"setup_bad_paths\":$setup_bad,\"hold_bad_paths\":$hold_bad}"
    close $f
    if {$wns < 0 || $whs < 0 || $setup_bad || $hold_bad} {error "Final core post-route timing failed"}
    puts "FINAL_IMPLEMENT_COMPLETE"
} elseif {$stage eq "power"} {
    if {![file exists $out/functional_route_gate.json]} {error "verified functional/route evidence required"}
    open_checkpoint $out/routed.dcp
    report_power -file $out/routed_power.rpt
    puts "FINAL_POWER_COMPLETE"
} elseif {$stage eq "project"} {
    # Source review/reproduction project. Routed DCP remains authoritative.
    create_project final_accelerator $out/gui_project -part xc7a100tcsg324-1
    set f [open $out/sources.txt r]
    foreach src [split [read $f] "\n"] {if {[string trim $src] ne ""} {add_files [string trim $src]}}
    close $f
    if {$memory eq "bmem"} {
        set_property verilog_define USE_BMEM [current_fileset]
        foreach depth {196 128 29280 163} {add_files $ipdir/ip/bmem_$depth/bmem_$depth.xci}
    }
    add_files -fileset constrs_1 $root/06_fpga/constraints/accelerator_top_ooc.xdc
    set_property top accelerator_top [current_fileset]
    set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt [get_runs synth_1]
    update_compile_order -fileset sources_1
    puts "FINAL_PROJECT_COMPLETE"
} else {error "unknown stage"}
exit
