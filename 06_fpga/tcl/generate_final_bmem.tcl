# Reproducible native single-port Block Memory Generator, Vivado 2025.2.
set out [lindex $argv 0]
set_param general.maxThreads 6
create_project bmem_generation $out/project -part xc7a100tcsg324-1
file mkdir $out/ip
foreach depth {196 128 29280 163} {
    create_ip -name blk_mem_gen -vendor xilinx.com -library ip -version 8.4 -module_name bmem_$depth -dir $out/ip
    set_property -dict [list CONFIG.Memory_Type {Single_Port_RAM} CONFIG.Algorithm {Minimum_Area} \
        CONFIG.Write_Width_A {32} CONFIG.Read_Width_A {32} CONFIG.Write_Depth_A $depth \
        CONFIG.Enable_A {Use_ENA_Pin} CONFIG.Operating_Mode_A {NO_CHANGE} \
        CONFIG.Use_Byte_Write_Enable {false} CONFIG.Use_RSTA_Pin {false} \
        CONFIG.Register_PortA_Output_of_Memory_Primitives {false} \
        CONFIG.Register_PortA_Output_of_Memory_Core {false} \
        CONFIG.Load_Init_File {false}] [get_ips bmem_$depth]
    generate_target all [get_ips bmem_$depth]
    report_property [get_ips bmem_$depth] -file $out/bmem_${depth}_properties.rpt
}
synth_ip [get_ips]
puts "FINAL_BMEM_IP_COMPLETE"
exit
