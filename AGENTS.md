# kleaflet.r: project context

## Goal

Draw a complete interactive leaflet map (coordinates, colours, legend,
popups, labels, groups, base map, view) in one short call, and keep maps
composable through the `kleaflet` S3 class: the leaflet counterpart of
kggplot.

Test of an addition: does it shorten or simplify a common leaflet map,
without hiding leaflet (`as_leaflet()` always gives a regular map back)?

Quality attributes, in order (proposed 2026-12-20, #2, **to be
confirmed**): ease of maintenance, API stability, speed of the rendered
map.

## Decisions in force

- 2026-12-20 (#2): the package structure and its CI follow kpkg.r
  (`use_kpkg_github()`, `use_kpkg_docker()`), called at the major tag
  `@v1`, not copied. No `dev/build_site.R`: the CI runs
  `pkgdown::build_site()`. The "Get started" vignette is
  `vignettes/kleaflet-r.Rmd`, the name pkgdown expects.
- 2026-10 (NEWS 0.0.0.9000): the default base maps are Esri tiles, not
  CARTO, which returns an "API key required" watermark; only the `dark`
  theme still uses CARTO.
- 2026-10 (NEWS 0.0.0.9000): above 500 features, the map is drawn on a
  canvas (`preferCanvas`).

## How to check a change

- `devtools::document()`, `devtools::test()`, `devtools::check()`;
- `lintr::lint_package()` (80 characters per line, `.lintr`);
- `devtools::build_readme()` after editing `README.Rmd`;
- the `CI` workflow (check, coverage, site) runs in the image of the
  `Dockerfile`: a new system dependency goes there.
