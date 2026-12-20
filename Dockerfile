# Template kpkg.r 1.3.0: docker/Dockerfile
# Image of the CI of kleaflet.r, built by the workflow r-image of kpkg.r
# (see vignette("ci", package = "kpkg.r")). The jobs that run in it do not
# install the dependencies: keep the lines that install them below.

# DESCRIPTION with a constant version, to install the dependencies: a new
# version of the package alone then reuses their layers from the cache
# (kpkg.r#50)
FROM rocker/r-ver:latest AS description
COPY DESCRIPTION /tmp/
RUN sed -i 's/^Version: .*/Version: 0.0.0/' /tmp/DESCRIPTION

FROM rocker/r-ver:latest

# pandoc, for the vignettes and the README (rmarkdown). The package of
# Ubuntu, not /rocker_scripts/install_pandoc.sh: the script asks the GitHub
# API for the latest version, which often refuses the runners (rate limit).
# curl, gpg and git: codecov/codecov-action stops without them (coverage,
# kpkg.r#66, kpkg.r#86)
RUN apt-get update -qq \
  && apt-get install -y -qq --no-install-recommends pandoc curl gpg git \
  && rm -rf /var/lib/apt/lists/*

RUN R -q -e "install.packages('pak')"

WORKDIR /opt/kleaflet.r

# r-image passes the hash of the commits of the remotes of DESCRIPTION: a
# new commit installs the dependencies again
ARG REMOTES_SHA

# Copy only the file needed for the dependencies (see .dockerignore)
COPY --from=description /tmp/DESCRIPTION ./

# The dependencies, with Suggests and Config/Needs/website (packages that
# only the site needs). pak does not apply Remotes to this field: write there
# the source of a package that is not on CRAN
RUN R -q -e "Sys.setenv(PAK_VERBOSE = 'true'); \
    pak::local_install_dev_deps( \
      dependencies = c('all', 'Config/Needs/website'))"

# Packages of the CI jobs (not in DESCRIPTION): rcmdcheck (check), covr and
# xml2 (coverage, xml2 is needed by covr::to_cobertura()), pkgdown (site)
RUN R -q -e "pak::pkg_install(c('rcmdcheck', 'covr', 'xml2', 'pkgdown'))"
