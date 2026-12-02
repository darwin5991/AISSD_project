# Installed Vivado command discovery; do not capture unrelated desktop content.
puts "GUI_PROBE_VERSION [version -short]"
foreach cmd {start_gui show_schematic write_schematic export_schematic write_hw_platform} {
    puts "GUI_PROBE_COMMAND $cmd [info commands $cmd]"
    if {[llength [info commands $cmd]]} {catch {help $cmd} result; puts $result}
}
if {[catch {write_schematic -force probe.pdf} why]} {puts "GUI_EXPORT_PROBE_FAILED $why"}
puts "GUI_PROBE_COMPLETE"
exit
