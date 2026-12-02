# 100 MHz internal register paths; external command/DMEM/reset not board-timed.
create_clock -name accelerator_clk -period 10.000 [get_ports clk]
