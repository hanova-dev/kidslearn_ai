# FYP-I report

- `KidsLearn_AI_Report.pdf`: the final report (7th semester, 104 pages), in the department's new documentation template (5 chapters).
- `latex/`: the LaTeX source. `main.tex` loads the front pages and chapters from `sections/` and the references from `project_references.bib` (BibTeX, plain style). To build it, put `main.tex`, `project_references.bib`, `comsats.jpg`, `sections/` and `figures/` in an Overleaf project and compile with pdfLaTeX.
- `latex/diagrams_src/puml/`: the PlantUML source of the UML diagrams. Render one with `java -jar plantuml.jar -tpng <file>.puml`.
