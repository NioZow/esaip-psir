filiere := "IRA"
output_pdf := "out/PSIR_" + filiere + "2026_Boistault_Baron_Cartier_Chaslin_Leviautre.pdf"

default:
    @ just --list

# Compile the PSIR article PDF
compile:
    @ mkdir -p out
    @ typst compile --font-path assets main.typ {{output_pdf}}
    @ echo "Built {{output_pdf}}"

# Watch for changes and auto-recompile
watch:
    @ mkdir -p out
    @ typst watch --font-path assets main.typ {{output_pdf}}

# Watch for changes and auto-recompile
watch-html:
    @ mkdir -p out
    @ typst watch --font-path assets --features html --port 27759 -f html main.typ out/main.html 

# Clean build artifacts
clean:
    @ rm -rf out/
