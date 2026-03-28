# -----------------------------------------------------------------------------
# File        : simulation.tcl
# Project     : RISC-V Processor
# Description : Behavioral simulation script for the RISC-V core using ModelSim.
#
# Directory structure:
#   ../src      - RTL VHDL files
#   ../tb       - testbench VHDL files
#   ./work      - simulation library (generated)
#
# Flow:
#   1. Create and map ModelSim work library
#   2. Compile RTL modules
#   3. Compile top-level design and testbench
#   4. Run simulation with waveform setup
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Paths and design variables
# -----------------------------------------------------------------------------

# Working library directory
set work "./work"

# Source directories (relative to /scripts)
set srcD "../src"
set tbD  "../tb"

# Top-level design and testbench
set top  "riscv_core"
set tb   "${top}_tb"

# Waveform configuration file (optional)
set wave "${top}_wave"

# RTL modules (compile order matters)
set modules [list \
    "dpm" \
    "riscv_pkg" \
    "riscv_halfadder" \
    "riscv_adder" \
    "riscv_alu" \
    "riscv_pc" \
    "riscv_rf" \
    "riscv_ex" \
    "riscv_fetch" \
    "riscv_me" \
    "riscv_id" \
    "riscv_wb" \
]

# -----------------------------------------------------------------------------
# Library setup
# -----------------------------------------------------------------------------

# Initialize local modelsim.ini
vmap -c

# Recreate working library
if { [file exists $work] } {
    vdel -all -lib $work
}

vlib $work
vmap work $work

# -----------------------------------------------------------------------------
# RTL compilation
# -----------------------------------------------------------------------------

# Compile all RTL modules
foreach module $modules {
    vcom -2008 -work work $srcD/$module.vhd
}

# Compile top-level design
vcom -2008 -work work $srcD/$top.vhd

# Compile testbench
vcom -2008 -work work $tbD/$tb.vhd

# -----------------------------------------------------------------------------
# Simulation
# -----------------------------------------------------------------------------

# Launch simulation
vsim work.$tb

# Load waveform configuration if available
if { [file exists "$wave.do"] } {
    do $wave.do
}

# Run simulation
run -all