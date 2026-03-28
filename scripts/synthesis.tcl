# -----------------------------------------------------------------------------
# File        : synthesis.tcl
# Project     : RISC-V Processor
# Description : RTL synthesis script for the RISC-V core as part of the digital
#               ASIC design flow.
#
# Flow stages:
#   1. Configure synthesis environment and search paths
#   2. Read standard-cell timing and physical libraries
#   3. Read and elaborate VHDL RTL
#   4. Apply timing constraints
#   5. Run synthesis (generic, mapped, optimized)
#   6. Export synthesized netlists, SDF, and reports
#
# Notes:
# - This script assumes the required environment variables are already defined:
#     SRC_DIR, FE_TIM_LIB, BE_QRC_LIB, BE_LEF_LIB,
#     CONST_DIR, SYN_REP_DIR, SYN_NET_DIR
# - Tool/library names are kept as used in the academic project flow.
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Tool setup
# -----------------------------------------------------------------------------

# Set verbosity and VHDL version
set_db information_level 9
set_db hdl_vhdl_read_version 2008

# Set HDL and library search paths
set_db init_hdl_search_path $::env(SRC_DIR)
set_db init_lib_search_path [list \
    $::env(FE_TIM_LIB) \
    $::env(BE_QRC_LIB) \
    $::env(BE_LEF_LIB) \
]

# -----------------------------------------------------------------------------
# Library and technology setup
# -----------------------------------------------------------------------------

# Read timing libraries for synthesis
read_libs -max_libs slow_vdd1v0_basicCells.lib -min_libs fast_vdd1v0_basicCells.lib

# Read physical and parasitic technology files
read_physical -lef gsclib045_tech.lef
read_qrc gpdk045.tch

# Set interconnect estimation mode
set_db interconnect_mode ple

# -----------------------------------------------------------------------------
# RTL input
# -----------------------------------------------------------------------------

# Read RTL source files
read_hdl -vhdl \
    riscv_pkg.vhd \
    riscv_halfadder.vhd \
    riscv_adder.vhd \
    riscv_alu.vhd \
    riscv_pc.vhd \
    riscv_rf.vhd \
    riscv_decoder.vhd \
    riscv_DMEM.vhd \
    riscv_ex.vhd \
    riscv_fetch.vhd \
    riscv_me.vhd \
    riscv_predecode.vhd \
    riscv_id.vhd \
    riscv_wb.vhd

# Read top-level design
read_hdl -vhdl riscv_core.vhd

# Elaborate the design hierarchy
elaborate riscv_core

# Check for unresolved design issues
check_design -unresolved

# -----------------------------------------------------------------------------
# Constraint input
# -----------------------------------------------------------------------------

# Read timing constraints
read_sdc $::env(CONST_DIR)/timing.sdc

# Generate initial timing and clock reports
report_timing -lint > $::env(SYN_REP_DIR)/riscv_core.timing_lint.rpt
report_clocks > $::env(SYN_REP_DIR)/riscv_core.clk.rpt
report_clocks -generated > $::env(SYN_REP_DIR)/riscv_core.gen_clk.rpt

# -----------------------------------------------------------------------------
# Synthesis
# -----------------------------------------------------------------------------

# Generic synthesis
set_db syn_generic_effort high
syn_generic riscv_core
write_hdl > $::env(SYN_NET_DIR)/riscv_core.syn_gen.v

# Technology mapping
set_db syn_map_effort high
syn_map riscv_core
write_hdl > $::env(SYN_NET_DIR)/riscv_core.syn_map.v

# Optimization
set_db syn_opt_effort high
syn_opt riscv_core
write_hdl > $::env(SYN_NET_DIR)/riscv_core.syn_opt.v

# -----------------------------------------------------------------------------
# Final outputs
# -----------------------------------------------------------------------------

# Final synthesized netlist
write_hdl > $::env(SYN_NET_DIR)/riscv_core.syn.v

# Export timing annotation and synthesized constraints
write_sdf -nonegchecks -setuphold split -version 2.1 > $::env(SYN_NET_DIR)/riscv_core.syn.sdf
write_sdc > $::env(CONST_DIR)/riscv_core.syn.sdc

# -----------------------------------------------------------------------------
# Report generation
# -----------------------------------------------------------------------------

report_timing > $::env(SYN_REP_DIR)/riscv_core.syn.timing.rpt
report_area   > $::env(SYN_REP_DIR)/riscv_core.syn.area.rpt
report_gates  > $::env(SYN_REP_DIR)/riscv_core.syn.gates.rpt
report_power  > $::env(SYN_REP_DIR)/riscv_core.syn.power.rpt