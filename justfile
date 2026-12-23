# Requires a POSIX-compatible shell on Windows (e.g. Git Bash / sh.exe).
# Linux/macOS users can use their default shell.

# --- Project Configuration ---
project := "sim-split"
kicad_version := "10.0"

# --- Derived Variables ---
board := project + ".kicad_pcb"
sch_file := project + ".kicad_sch"

# --- Render Options (shared base, plus extra options for the angled and flat views) ---
render_opts := "--background transparent --quality basic --width 1280 --height 1024"
render_angled := "--rotate -45,0,45 --zoom 1.05"
render_flat := "--zoom 1.2"

# --- OS-Specific Commands ---
python := if os() == "windows" { "'C:/Program Files/KiCad/" + kicad_version + "/bin/python.exe'" } else { "python3" }
ibom_cmd := if os() == "windows" { python + " '" + env_var("USERPROFILE") + "/Documents/KiCad/" + kicad_version + "/3rdparty/plugins/org_openscopeproject_InteractiveHtmlBom/generate_interactive_bom.py'" } else { "generate_interactive_bom" }

# Show available commands by default
default:
    @just --list

# Generate all files (fab files, schematic PDF, renders, BOMs, STEP)
all: fab schematic step render bom

# Run electrical and design rule checks (fails on any violation)
check: erc drc

# Run schematic Electrical Rules Check
erc:
    @echo "Running ERC..."
    mkdir -p fab/reports
    kicad-cli sch erc -o fab/reports/{{ project }}-erc.rpt --exit-code-violations {{ sch_file }}

# Run PCB Design Rules Check (including schematic parity)
drc:
    @echo "Running DRC..."
    mkdir -p fab/reports
    kicad-cli pcb drc -o fab/reports/{{ project }}-drc.rpt --schematic-parity --exit-code-violations {{ board }}

# Export fabrication files (Gerbers, drill) and the Gerber zip, after ERC/DRC pass
fab: check
    @echo "Exporting Gerbers and drill files..."
    mkdir -p fab/board
    kicad-cli pcb export gerbers -o fab/board/ --board-plot-params {{ board }}
    kicad-cli pcb export drill -o fab/board/ --excellon-separate-th {{ board }}
    @echo "Zipping Gerbers and drill files..."
    cd fab/board && {{ python }} -c "import glob, zipfile; z = zipfile.ZipFile('../{{ project }}-gerbers.zip', 'w', zipfile.ZIP_DEFLATED); [z.write(f) for f in sorted(glob.glob('*'))]; z.close()"

# Generate all Bill of Materials (CSV + Interactive HTML)
bom: bom-csv ibom

# Export standard CSV BOM for PCBA manufacturing
bom-csv:
    @echo "Exporting standard CSV BOM..."
    mkdir -p bom
    kicad-cli sch export bom -o bom/{{ project }}-bom.csv --preset "Simple BOM" {{ sch_file }}

# Export Interactive HTML BOM for manual assembly
ibom:
    @echo "Exporting Interactive HTML BOM..."
    mkdir -p bom
    {{ ibom_cmd }} --no-browser --use-ini {{ board }}

# Export schematic PDF
schematic:
    @echo "Exporting schematic PDF..."
    mkdir -p docs
    kicad-cli sch export pdf -o docs/{{ project }}-schematic.pdf --theme "KiCad Default" --no-background-color {{ sch_file }}

# NOTE: kicad-cli render inherits your global KiCad 3D viewer settings (colors, visibility, etc.).
# The repository images were generated using KiCad's default 3D viewer configuration.

# Render 3D images (angled and flat, top and bottom)
render:
    @echo "Rendering 3D images..."
    mkdir -p assets/images
    kicad-cli pcb render -o assets/images/board-front.png --side top {{ render_opts }} {{ render_angled }} {{ board }}
    kicad-cli pcb render -o assets/images/board-back.png --side bottom {{ render_opts }} {{ render_angled }} {{ board }}
    kicad-cli pcb render -o assets/images/board-top.png --side top {{ render_opts }} {{ render_flat }} {{ board }}
    kicad-cli pcb render -o assets/images/board-bottom.png --side bottom {{ render_opts }} {{ render_flat }} {{ board }}

# Download the RJ45 jack 3D model (LCSC C386758) used by the RJ45_Ninigi_GE footprint (needs easyeda2kicad)
models:
    @echo "Downloading RJ45 3D model..."
    mkdir -p .models-tmp
    easyeda2kicad --3d --lcsc_id C386758 --output .models-tmp/rj45 --overwrite
    cp .models-tmp/rj45.3dshapes/*.step libs/sim-split.3dshapes/RJ45_Ninigi_GE.step
    rm -rf .models-tmp

# Export 3D STEP model (run `just models` first for the RJ45 jack bodies)
step:
    @echo "Exporting STEP model..."
    @test -f libs/sim-split.3dshapes/RJ45_Ninigi_GE.step || echo "Warning: RJ45 model missing, the jacks will have no 3D body. Run 'just models' first."
    mkdir -p cad
    kicad-cli pcb export step -o cad/{{ project }}.step --grid-origin --subst-models -f {{ board }}

# Clean all generated files (preserves tracked assets)
clean:
    @echo "Cleaning build artifacts..."
    rm -rf fab/ cad/ bom/
    rm -f docs/{{ project }}-schematic.pdf
