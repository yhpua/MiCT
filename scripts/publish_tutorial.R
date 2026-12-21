# Publish externally rendered HTML tutorials into the MiCT pkgdown website.
# Requires: xml2, rvest, yaml. Run from the MiCT repository root.
#
# Example:
# source("scripts/publish_tutorial.R")
# publish_tutorial(file.choose(), title = "Longitudinal CFA")
#
# The original Quarto document should be self-contained, or its accompanying
# resource directory must already be present under docs/tutorials/.
publish_tutorial <- function(source_html,
                             slug = tools::file_path_sans_ext(basename(source_html)),
                             title = NULL,
                             docs_dir = "docs",
                             section = "tutorials",
                             config_file = "_pkgdown.yml") {
  stopifnot(length(source_html) == 1L, file.exists(source_html))
  for (pkg in c("xml2", "rvest", "yaml")) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      stop("Install the required package: ", pkg, call. = FALSE)
    }
  }
  if (!file.exists(config_file)) stop("Missing ", config_file, call. = FALSE)
  home <- file.path(docs_dir, "index.html")
  if (!file.exists(home)) stop("Build pkgdown first; missing ", home, call. = FALSE)
  css <- file.path(docs_dir, section, "mict-navbar-fix.css")
  if (!file.exists(css)) {
    stop("Missing existing navbar compatibility stylesheet: ", css, call. = FALSE)
  }
  if (!grepl("^[A-Za-z0-9][A-Za-z0-9._-]*$", slug) ||
      slug %in% c(".", "..", "index")) {
    stop("slug must be a safe filename (and not 'index').", call. = FALSE)
  }
  if (!identical(section, "tutorials")) {
    stop("This publisher currently supports section = 'tutorials' only.", call. = FALSE)
  }

  # Parse all inputs before modifying either output.
  pkg <- xml2::read_html(home)
  tut <- xml2::read_html(source_html)
  nav <- rvest::html_element(pkg, "nav.navbar")
  if (inherits(nav, "xml_missing")) stop("pkgdown navbar not found.", call. = FALSE)
  if (is.null(title)) {
    title_node <- rvest::html_element(tut, "head title")
    title <- if (inherits(title_node, "xml_missing")) {
      gsub("[_-]", " ", slug)
    } else {
      trimws(xml2::xml_text(title_node))
    }
  }
  if (length(title) != 1L || is.na(title) || !nzchar(trimws(title))) {
    stop("Provide a nonempty tutorial title.", call. = FALSE)
  }
  title <- trimws(title)
  href <- paste0("tutorials/", slug, ".html")

  config <- yaml::read_yaml(config_file)
  if (is.null(config$navbar)) config$navbar <- list()
  if (is.null(config$navbar$components)) config$navbar$components <- list()
  components <- config$navbar$components

  # Keep existing entries, including the original Getting Started tutorial.
  previous <- components$tutorials_page
  if (is.null(previous)) previous <- components$tutorials
  entries <- previous$menu
  if (is.null(entries)) {
    entries <- list()
    if (!is.null(previous$href)) {
      entries[[1L]] <- list(
        text = if (identical(previous$href,
                             "tutorials/Getting_Started_with_MiCT.html")) {
          "Getting Started with MiCT"
        } else {
          previous$text %||% "Tutorial"
        },
        href = previous$href
      )
    }
  }
  # Local helper: no additional packages needed.
  menu_href <- function(x) if (is.list(x)) x$href else NULL
  already <- which(vapply(entries, function(x) identical(menu_href(x), href),
                          logical(1)))
  new_entry <- list(text = title, href = href)
  if (length(already)) {
    entries[[already[[1L]]]] <- new_entry
    if (length(already) > 1L) entries <- entries[-already[-1L]]
  } else {
    entries[[length(entries) + 1L]] <- new_entry
  }
  config$navbar$components$tutorials_page <- list(text = "Tutorials", menu = entries)
  config$navbar$components$tutorials <- NULL

  # Ensure Tutorials appears in the navbar exactly once.
  if (is.null(config$navbar$structure)) config$navbar$structure <- list()
  left <- config$navbar$structure$left
  if (is.null(left)) left <- c("reference", "tutorials_page", "news")
  left[left == "tutorials"] <- "tutorials_page"
  if (!("tutorials_page" %in% left)) left <- c(left, "tutorials_page")
  config$navbar$structure$left <- left[!duplicated(left)]

  # Build the standalone page navbar from the current pkgdown navbar.
  old <- rvest::html_elements(
    tut, "nav#mict-package-nav, nav[data-mict-pkgdown-nav='true']"
  )
  if (length(old)) xml2::xml_remove(old)
  nc <- xml2::read_html(as.character(nav)) |> rvest::html_element("nav")
  xml2::xml_set_attr(nc, "data-mict-pkgdown-nav", "true")

  # Replace the existing Tutorials nav item with the up-to-date menu.
  tutorial_links <- rvest::html_elements(nc, "a.nav-link")
  tutorial_links <- Filter(function(a) {
    h <- xml2::xml_attr(a, "href")
    !is.na(h) && (grepl("^tutorials/", h) ||
      identical(trimws(xml2::xml_text(a)), "Tutorials"))
  }, as.list(tutorial_links))
  if (length(tutorial_links)) {
    item <- xml2::xml_parent(tutorial_links[[1L]])
    xml2::xml_set_attr(item, "class", "nav-item dropdown")
    for (child in xml2::xml_children(item)) xml2::xml_remove(child)
    toggle <- xml2::xml_add_child(item, "a", "Tutorials")
    xml2::xml_set_attr(toggle, "class", "nav-link dropdown-toggle")
    xml2::xml_set_attr(toggle, "href", "#")
    xml2::xml_set_attr(toggle, "role", "button")
    xml2::xml_set_attr(toggle, "data-bs-toggle", "dropdown")
    xml2::xml_set_attr(toggle, "aria-expanded", "false")
    menu <- xml2::xml_add_child(item, "ul")
    xml2::xml_set_attr(menu, "class", "dropdown-menu")
    for (entry in entries) {
      li <- xml2::xml_add_child(menu, "li")
      a <- xml2::xml_add_child(li, "a", as.character(entry$text))
      xml2::xml_set_attr(a, "class", "dropdown-item")
      xml2::xml_set_attr(a, "href", as.character(entry$href))
    }
  } else {
    stop("Could not locate the Tutorials link in the existing pkgdown navbar.",
         call. = FALSE)
  }

  # Rebase pkgdown URLs for pages one directory below docs/.
  for (n in rvest::html_elements(nc, "*")) {
    for (attr in c("href", "src", "action", "data-search-index")) {
      v <- xml2::xml_attr(n, attr)
      if (is.na(v) || !nzchar(v) ||
          grepl("^(https?:|//|mailto:|tel:|#|data:|javascript:)", v)) next
      xml2::xml_set_attr(n, attr, paste0("../", sub("^\\./", "", v)))
    }
  }

  hd <- rvest::html_element(tut, "head")
  # Remove prior integration assets when republishing a previously integrated HTML.
  for (node in rvest::html_elements(
    hd, "#mict-pkgdown-integration, #mict-navbar-fix, [data-mict-dependency]"
  )) xml2::xml_remove(node)
  deps <- rvest::html_elements(pkg, "head link[rel='stylesheet'], head script[src]")
  deps <- deps[!grepl(
    "bootstrap-5\\.3\\.1|headroom|bootstrap-toc|clipboard\\.js",
    vapply(deps, function(n) paste0(xml2::xml_attr(n, "href"), " ",
                                      xml2::xml_attr(n, "src")), character(1))
  )]
  for (n in deps) {
    cl <- xml2::read_html(as.character(n)) |>
      rvest::html_element("link, script")
    for (attr in c("href", "src")) {
      v <- xml2::xml_attr(cl, attr)
      if (!is.na(v) && nzchar(v) &&
          !grepl("^(https?:|//|data:)", v)) {
        xml2::xml_set_attr(cl, attr, paste0("../", sub("^\\./", "", v)))
      }
    }
    xml2::xml_set_attr(cl, "data-mict-dependency", "true")
    xml2::xml_add_child(hd, cl)
  }
  style <- xml2::xml_add_child(hd, "style",
    'body{padding-top:70px!important}nav[data-mict-pkgdown-nav="true"]{width:100%!important;left:0!important;right:0!important}')
  xml2::xml_set_attr(style, "id", "mict-pkgdown-integration")
  link <- xml2::xml_add_child(hd, "link")
  xml2::xml_set_attr(link, "rel", "stylesheet")
  xml2::xml_set_attr(link, "href", "mict-navbar-fix.css")
  xml2::xml_set_attr(link, "id", "mict-navbar-fix")
  body <- rvest::html_element(tut, "body")
  first <- xml2::xml_child(body, 1L)
  if (inherits(first, "xml_missing")) {
    xml2::xml_add_child(body, nc)
  } else {
    xml2::xml_add_sibling(first, nc, .where = "before")
  }

  outdir <- file.path(docs_dir, section)
  dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
  outfile <- file.path(outdir, paste0(slug, ".html"))
  # Stage both files, then replace only after successful parsing and rendering.
  tmp_html <- tempfile(fileext = ".html")
  tmp_yaml <- tempfile(fileext = ".yml")
  on.exit(unlink(c(tmp_html, tmp_yaml)), add = TRUE)
  xml2::write_html(tut, tmp_html, options = "format")
  yaml::write_yaml(config, tmp_yaml)
  if (!file.copy(tmp_html, outfile, overwrite = TRUE)) {
    stop("Could not write ", outfile, call. = FALSE)
  }
  if (!file.copy(tmp_yaml, config_file, overwrite = TRUE)) {
    stop("Could not update ", config_file, call. = FALSE)
  }
  message("Published: ", outfile)
  message("Registered in navbar: ", title)
  message("Next: rebuild pkgdown, or commit and push for GitHub Actions to rebuild.")
  invisible(outfile)
}

`%||%` <- function(x, y) if (is.null(x)) y else x
