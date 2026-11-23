default:
    @ just --list

# Compile the PSIR article PDF
compile:
    @ mkdir -p out
    @ typst compile main.typ out/article.pdf
    @ echo "Built out/article.pdf"

# Watch for changes and auto-recompile
watch:
    @ mkdir -p out
    @ typst watch main.typ out/article.pdf 

# Watch for changes and auto-recompile
watch-html:
    @ mkdir -p out
    @ typst watch --features html --port 27759 -f html main.typ out/main.html 

# Clean build artifacts
clean:
    @ rm -rf out/
